{
  pkgs,
  lib,
  env,
}: {
  # `nix flake update` has no hooks, so nvfetcher sources are bumped alongside it here.
  update = {
    type = "app";
    meta.description = "Update flake inputs and nvfetcher sources";
    program = lib.getExe (pkgs.writeShellApplication {
      name = "update";
      runtimeInputs = [pkgs.git pkgs.nvfetcher pkgs.alejandra];
      text = ''
        cd "$(git rev-parse --show-toplevel)"
        nix flake update
        nvfetcher
        alejandra --quiet _sources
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
