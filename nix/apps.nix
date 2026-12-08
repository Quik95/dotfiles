{
  pkgs,
  lib,
  env,
}: {
  # `nix flake update` has no hooks, so nvfetcher sources are bumped alongside it here.
  # Sources marked `pinned = true` in nvfetcher.toml are only reported when a new
  # version exists; `nix run .#update -- <name>...` bumps them after review.
  update = {
    type = "app";
    meta.description = "Update flake inputs and unpinned nvfetcher sources; report pinned ones";
    program = lib.getExe (pkgs.writeShellApplication {
      name = "update";
      # curl and jq also serve the `src.cmd` entries in nvfetcher.toml.
      runtimeInputs = [pkgs.git pkgs.nvfetcher pkgs.alejandra pkgs.curl pkgs.jq pkgs.remarshal];
      text = ''
        cd "$(git rev-parse --show-toplevel)"
        tmp=$(mktemp -d)
        trap 'rm -rf "$tmp"' EXIT

        if [ $# -gt 0 ]; then
          for name in "$@"; do
            if ! toml2json nvfetcher.toml | jq -e --arg n "$name" 'has($n)' >/dev/null; then
              echo "unknown nvfetcher source: $name" >&2
              exit 1
            fi
            toml2json nvfetcher.toml \
              | jq --arg n "$name" 'del(.[$n].pinned)' \
              | json2toml >"$tmp/nvfetcher.toml"
            pattern=$(printf '%s' "$name" | sed 's/[][\\.^$*+?(){}|]/\\&/g')
            nvfetcher -c "$tmp/nvfetcher.toml" --filter "^$pattern\$"
          done
          # The temporary configs record `pinned: false`; regenerate from the real
          # config without checking any versions to restore the flags.
          nvfetcher --filter '^$'
          alejandra --quiet _sources
          exit 0
        fi

        nix flake update
        nvfetcher
        alejandra --quiet _sources

        for name in $(toml2json nvfetcher.toml | jq -r 'to_entries[] | select(.value.pinned) | .key'); do
          toml2json nvfetcher.toml \
            | jq --arg n "$name" '{($n): (.[$n] | del(.pinned))}' \
            | json2toml >"$tmp/$name.toml"
          nvfetcher -c "$tmp/$name.toml" -o "$tmp/$name" >/dev/null
          current=$(jq -r --arg n "$name" '.[$n].version' _sources/generated.json)
          latest=$(jq -r --arg n "$name" '.[$n].version' "$tmp/$name/generated.json")
          if [ "$current" != "$latest" ]; then
            echo "$name: new version $latest (pinned: $current); review before bumping"
            echo "  source: $(jq -r --arg n "$name" '.[$n].src | .url // if .type == "github" then "https://github.com/\(.owner)/\(.repo)/tree/\(.rev)" else del(.sha256, .name) | tojson end' "$tmp/$name/generated.json")"
            echo "  bump:   nix run .#update -- $name"
          fi
        done
      '';
    });
  };

  # `nix run .#vm-start -- <host>`: runs the host's build-vm variant in the
  # background as the user unit nixos-vm-<host>; the serial console goes to the journal.
  vm-start = {
    type = "app";
    meta.description = "Build and start a host's NixOS VM in a background user unit";
    program = lib.getExe (pkgs.writeShellApplication {
      name = "vm-start";
      runtimeInputs = [pkgs.git pkgs.jq];
      text = ''
        host="''${1:?usage: vm-start <host>}"
        unit="nixos-vm-$host"
        if systemctl --user is-active --quiet "$unit"; then
          echo "$unit is already running" >&2
          exit 1
        fi

        cd "$(git rev-parse --show-toplevel)"
        vm=$(nix build --no-link --print-out-paths ".#nixosConfigurations.$host.config.system.build.vm")
        port=$(nix eval --json ".#nixosConfigurations.$host.config.virtualisation.vmVariant.virtualisation.forwardPorts" \
          | jq -r 'map(select(.guest.port == 22)) | first | .host.port // empty')

        systemd-run --user --quiet --collect --unit="$unit" "$vm/bin/run-$host-vm"
        echo "Started $unit"
        echo "  console: journalctl --user -u $unit -f"
        if [ -n "$port" ]; then
          echo "  ssh:     ssh -p $port ${env.username}@localhost"
        fi
        echo "  stop:    nix run .#vm-stop -- $host"
      '';
    });
  };

  # `nix run .#vm-stop -- <host>`: powers the VM off over SSH, killing QEMU
  # only if the guest has not shut down within a minute.
  vm-stop = {
    type = "app";
    meta.description = "Power off a running NixOS VM over SSH or stop its QEMU unit";
    program = lib.getExe (pkgs.writeShellApplication {
      name = "vm-stop";
      runtimeInputs = [pkgs.git pkgs.jq pkgs.openssh];
      text = ''
        host="''${1:?usage: vm-stop <host>}"
        unit="nixos-vm-$host"
        if ! systemctl --user is-active --quiet "$unit"; then
          echo "$unit is not running" >&2
          exit 1
        fi

        cd "$(git rev-parse --show-toplevel)"
        port=$(nix eval --json ".#nixosConfigurations.$host.config.virtualisation.vmVariant.virtualisation.forwardPorts" \
          | jq -r 'map(select(.guest.port == 22)) | first | .host.port // empty')

        if [ -n "$port" ]; then
          # Host keys change whenever the VM disk is recreated.
          ssh -p "$port" -o BatchMode=yes -o ConnectTimeout=5 \
            -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=QUIET \
            ${env.username}@localhost sudo poweroff || true
          for _ in $(seq 60); do
            systemctl --user is-active --quiet "$unit" || {
              echo "$unit powered off"
              exit 0
            }
            sleep 1
          done
        fi

        echo "$unit did not power off; stopping QEMU" >&2
        systemctl --user stop "$unit"
      '';
    });
  };
}
