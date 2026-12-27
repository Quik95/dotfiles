{
  lib,
  pkgs,
  ...
}: let
  wifiManagerSync = pkgs.writeShellApplication {
    name = "wifi-manager-sync";
    runtimeInputs = [pkgs.coreutils pkgs.networkmanager];
    text = ''
      has_ethernet_connection() {
        shopt -s nullglob
        for iface in /sys/class/net/en* /sys/class/net/eth*; do
          if [ -e "$iface/carrier" ]; then
            carrier=$(cat "$iface/carrier" 2>/dev/null || echo "0")
            if [ "$carrier" = "1" ]; then
              shopt -u nullglob
              return 0
            fi
          fi
        done
        shopt -u nullglob
        return 1
      }

      get_wifi_state() {
        nmcli radio wifi
      }

      desired_wifi_state() {
        if has_ethernet_connection; then
          echo "disabled"
        else
          echo "enabled"
        fi
      }

      # Present only while WiFi is off because of this script. NetworkManager keeps
      # the radio state across reboots, so the marker has to survive them too.
      marker="$STATE_DIRECTORY/disabled-by-ethernet"

      sync_wifi_state() {
        local desired current
        desired=$(desired_wifi_state)
        current=$(get_wifi_state)

        if [ "$desired" = "disabled" ] && [ "$current" = "enabled" ]; then
          echo "Ethernet connected → disabling WiFi"
          nmcli radio wifi off
          touch "$marker"
        elif [ "$desired" = "enabled" ] && [ "$current" = "disabled" ] && [ ! -e "$marker" ]; then
          echo "No ethernet, but WiFi was turned off manually → leaving it off"
        elif [ "$desired" = "enabled" ] && [ "$current" = "disabled" ]; then
          echo "No ethernet → enabling WiFi"
          nmcli radio wifi on
          rm -f "$marker"
        else
          [ "$current" = "disabled" ] || rm -f "$marker"
          echo "WiFi state already correct ($([ "$current" = "enabled" ] && echo "on" || echo "off"))"
        fi
      }

      sync_wifi_state
    '';
  };
in {
  systemd.services.wifi-manager-sync = {
    description = "Synchronize WiFi state based on ethernet connectivity";
    after = ["network.target" "NetworkManager.service"];
    wants = ["network.target"];
    bindsTo = ["NetworkManager.service"];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = lib.getExe wifiManagerSync;
      RemainAfterExit = false;
      StateDirectory = "wifi-manager";
    };
  };

  systemd.timers.wifi-manager-sync = {
    description = "Debounce timer for WiFi state sync";
    unitConfig = {
      StartLimitIntervalSec = 0;
    };
    timerConfig = {
      OnActiveSec = "3s";
      AccuracySec = "1s";
    };
  };

  systemd.services.wifi-manager-resume = {
    description = "Sync WiFi state after system resume";
    after = ["suspend.target" "hibernate.target" "hybrid-sleep.target" "suspend-then-hibernate.target"];
    wantedBy = ["suspend.target" "hibernate.target" "hybrid-sleep.target" "suspend-then-hibernate.target"];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/systemctl restart wifi-manager-sync.timer";
    };
  };

  networking.networkmanager.dispatcherScripts = [
    {
      source = pkgs.writeShellScript "wifi-manager-dispatcher" ''
        ${pkgs.systemd}/bin/systemctl restart wifi-manager-sync.timer || true
      '';
      type = "basic";
    }
  ];
}
