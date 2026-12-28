{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (config.nixfiles.hardware.display) placedLayouts;

  addOutput = priority: monitor: let
    identities = lib.concatMap (identity: [identity.connector identity.vendor identity.product identity.serial]) monitor.identities;
    # kscreen-doctor rejects fractional refresh rates.
    refreshRate = builtins.floor (monitor.refreshRate + 0.5);
  in ''
    name=$(find_output ${lib.escapeShellArgs identities}) && args+=(
      "output.$name.enable"
      "output.$name.mirror.none"
      "output.$name.mode.${toString monitor.width}x${toString monitor.height}@${toString refreshRate}"
      "output.$name.scale.${builtins.toJSON monitor.scale}"
      "output.$name.position.${toString monitor.x},${toString monitor.y}"
      "output.$name.priority.${toString priority}"
    ) &&
  '';

  tryLayout = layout: ''
    args=()
    if [ "$count" -eq ${toString (lib.length layout)} ] &&
      ${lib.concatStrings (lib.imap1 addOutput layout)} true; then
      return 0
    fi
  '';

  applyLayout = pkgs.writeShellApplication {
    name = "plasma-monitors";
    runtimeInputs = [pkgs.coreutils pkgs.gnugrep pkgs.kdePackages.libkscreen pkgs.systemd];
    text = ''
      # Print vendor, product and serial from the EDID file $1, one per line, by
      # mutter's rules: the name and serial descriptors, or else the numeric fields.
      edid_identity() {
        local letters=@ABCDEFGHIJKLMNOPQRSTUVWXYZ
        local -a edid
        local code vendor product="" serial="" start byte char text
        read -r -a edid < <(od -An -v -tu1 -w128 -N128 "$1" 2>/dev/null) || return 1
        [ "''${#edid[@]}" -eq 128 ] || return 1

        code=$((edid[8] << 8 | edid[9]))
        vendor=''${letters:code >> 10 & 31:1}''${letters:code >> 5 & 31:1}''${letters:code & 31:1}

        for start in 54 72 90 108; do
          # Display descriptors start with two zeros, timings do not. Only the
          # product name (0xFC) and serial number (0xFF) matter here.
          case "''${edid[*]:start:4}" in
            "0 0 0 252" | "0 0 0 255") ;;
            *) continue ;;
          esac
          # Like libdisplay-info, end at a newline or NUL and keep trailing spaces.
          text=
          for byte in "''${edid[@]:start + 5:13}"; do
            [ "$byte" -ne 10 ] && [ "$byte" -ne 0 ] || break
            printf -v char '\\x%02x' "$byte"
            text+=$char
          done
          if [ "''${edid[start + 3]}" -eq 252 ]; then
            printf -v product '%b' "$text"
          else
            printf -v serial '%b' "$text"
          fi
        done

        [ -n "$product" ] || printf -v product '0x%02x%02x' "''${edid[11]}" "''${edid[10]}"
        [ -n "$serial" ] || printf -v serial '0x%02x%02x%02x%02x' "''${edid[15]}" "''${edid[14]}" "''${edid[13]}" "''${edid[12]}"
        printf '%s\n' "$vendor" "$product" "$serial"
      }

      # Print the connector of the first connected display matching one of the
      # identities given as <connector> <vendor> <product> <serial>.
      find_output() {
        local dir
        while [ $# -gt 0 ]; do
          for dir in /sys/class/drm/card*-"$1"; do
            if grep -qsx connected "$dir/status" && [ "$(edid_identity "$dir/edid")" = "$2"$'\n'"$3"$'\n'"$4" ]; then
              echo "$1"
              return 0
            fi
          done
          shift 4
        done
        return 1
      }

      # Print connectors with EDID checksums, so that swapping monitors on one
      # connector counts as a change.
      connected_displays() {
        local status
        for status in /sys/class/drm/card*-*/status; do
          if grep -qsx connected "$status"; then
            cksum "''${status%/status}/edid" 2>/dev/null || echo "$status"
          fi
        done
      }

      # A connector can report a display before its EDID is readable.
      edids_ready() {
        local status
        for status in /sys/class/drm/card*-*/status; do
          if grep -qsx connected "$status" && ! edid_identity "''${status%/status}/edid" >/dev/null; then
            echo "No EDID yet from ''${status%/status}" >&2
            return 1
          fi
        done
      }

      # Fill args for the layout made of exactly the connected displays.
      select_layout() {
        local count name
        count=$({ grep -lsx connected /sys/class/drm/card*-*/status || true; } | wc -l)
        ${lib.concatMapStrings tryLayout placedLayouts}
        echo "No declared layout for the connected displays, leaving it to KWin" >&2
        return 1
      }

      apply_layout() {
        local result
        # kscreen-doctor exits 0 after most errors, but on success it prints exactly
        # one line per enabled output, so empty output is a failure too. Qt would
        # send its warnings to the journal instead of stderr; capture its own ones
        # and drop unrelated Qt noise.
        local -x QT_FORCE_STDERR_LOGGING=1
        local -x QT_LOGGING_RULES="*=false;kscreen.doctor.warning=true"
        if ! result=$(kscreen-doctor "''${args[@]}" 2>&1) || grep -qvxE 'Enabling output [0-9]+' <<<"$result"; then
          echo "Could not apply the layout: $result" >&2
          return 1
        fi
        echo "Applied the layout: ''${args[*]}"
      }

      exec {events}< <(exec udevadm monitor --udev --subsystem-match=drm)
      monitor=$!
      trap 'kill "$monitor" 2>/dev/null || true' EXIT

      # The banner udevadm prints on start triggers the first pass. DRM events also
      # fire without a hotplug, so act only when the connected displays change;
      # manual changes then last until the next login or hotplug.
      args=()
      previous=
      attempts=0
      timeout=()
      while true; do
        status=0
        read -r "''${timeout[@]}" -u "$events" _ || status=$?
        if [ "$status" -eq 0 ]; then
          # Let the burst of events end and KWin load its own layout first.
          while read -r -t 2 -u "$events" _; do :; done
        elif [ "$status" -le 128 ]; then
          echo "udevadm monitor ended unexpectedly" >&2
          exit 1
        fi

        current=$(connected_displays)
        if [ "$current" != "$previous" ]; then
          previous=$current
          attempts=5
        fi
        timeout=()
        [ "$attempts" -gt 0 ] || continue

        # KWin turns the panel off while the lid is closed; do not turn it back on.
        # Opening the lid sends no DRM event, so check again while a layout waits.
        if grep -qs closed /proc/acpi/button/lid/*/state; then
          timeout=(-t 5)
        elif edids_ready && { ! select_layout || apply_layout; }; then
          attempts=0
        else
          attempts=$((attempts - 1))
          if [ "$attempts" -gt 0 ]; then
            timeout=(-t 2)
          else
            echo "Giving up until the connected displays change" >&2
          fi
        fi
      done
    '';
  };
in {
  # KWin keeps layouts in ~/.config/kwinoutputconfig.json, together with
  # brightness and every monitor ever connected, and rewrites the file itself.
  # Apply the declared layout through KScreen at login and on hotplug instead.
  systemd.user.services.plasma-monitors = lib.mkIf (placedLayouts != []) {
    Unit = {
      Description = "Apply the declared Plasma monitor layout";
      After = ["plasma-kwin_wayland.service" "graphical-session.target"];
      PartOf = ["graphical-session.target"];
    };
    Service = {
      ExecStart = lib.getExe applyLayout;
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = ["graphical-session.target"];
  };
}
