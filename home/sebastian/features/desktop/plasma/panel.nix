{
  config,
  lib,
  ...
}: {
  programs.plasma.panels = [
    {
      floating = true;
      # At fractional scale KSvg rounds the panel background down, while KWin rounds
      # the edge of maximized windows to nearest. At 1.35, 32 leaves a 1 px strip of
      # wallpaper between them (42 px vs 43 px); 34 gives 46 px for both.
      height =
        if config.nixfiles.hardware.display.scale == 1.35
        then 34
        else 32;
      location = "top";
      # `screen = "all"` depends on Plasma's screenCount at the moment the
      # startup script runs. If the external monitor is detected later, only
      # the primary-screen panel is created and plasma-manager will not rerun
      # the script because the config hash did not change.
      # A panel for a display that is not connected waits until it appears.
      screen = lib.range 0 (config.nixfiles.hardware.display.maxCount - 1);
      widgets = [
        "org.kde.plasma.kickoff"
        {
          iconTasks = {
            iconsOnly = false;
            launchers = [
              "applications:systemsettings.desktop"
              "applications:org.kde.dolphin.desktop"
              "applications:com.mitchellh.ghostty.desktop"
              "applications:firefox.desktop"
              "applications:mpv.desktop"
              "applications:dev.zed.Zed.desktop"
              "applications:org.kde.kate.desktop"
            ];
            behavior.showTasks = {
              onlyInCurrentScreen = true;
              onlyInCurrentDesktop = true;
            };
            behavior.middleClickAction = "close";
          };
        }
        {
          name = "org.muddyblack.tidesi";
          config.General = {
            claudeEnabled = true;
            openaiEnabled = true;
            sessionsEnabled = false;
            antigravityEnabled = false;
            kiroEnabled = false;
            grokEnabled = false;
            pinnedTab = "claude,openai";
            pollIntervalSec = 60;
            useThemeAccent = true;
          };
        }
        "org.kde.plasma.marginsseparator"
        {
          name = "com.pras.syspeek";
          config.General = {
            leftClickAction = 3; # Do Nothing
            useFixedWidth = false;
            fixedLabelWidth = true; # Fixed Value Width
            itemSpacing = 8;
            # No GPU usage: NVIDIA usage comes from NVML (`nvidia-smi`), and any NVML
            # client polling it keeps the dGPU out of D3cold (~7 W extra on battery).
            panelLayout = "cpu|cpu_temp|ram|swap|upload|download";
          };
        }
        {
          name = "org.kde.plasma.weather";
          # BBC resolves places at city level only. Format from kdeplasma-addons
          # ion_bbcukmet: "<name>, <container>, <country>|<BBC location id>".
          config.WeatherStation = {
            provider = "bbcukmet";
            placeInfo = "Poznań, Poland, PL|3088171";
            placeDisplayName = "Poznań, Poland, PL";
          };
        }
        {
          systemTray.items = {
            shown = [
              "org.kde.plasma.battery"
              "org.kde.plasma.bluetooth"
              "org.kde.plasma.networkmanagement"
              # On-screen keyboard toggle (plasma-keyboard, behavior.nix).
              "org.kde.plasma.manage-inputmethod"
              "org.kde.plasma.volume"
            ];
            # Keep phone and contact indicators in the tray overflow.
            hidden = ["org.kde.kdeconnect" "org.kde.merkuro.contact.applet"];
          };
        }
        {
          digitalClock = {
            time.format = "24h";
          };
        }
      ];
    }
  ];

  # Any change to a desktop script makes plasma-manager recreate every panel,
  # which resets the applets nested in the system tray, and its
  # `systemTray.items.configs` is not implemented. Plasma scripting cannot reach
  # those applets either, so write their config groups through the tray; the
  # plasmashell restart that follows the panel script loads them.
  programs.plasma.startup.desktopScript.tray_battery = {
    priority = 3;
    text = ''
      let trays = 0;
      let configured = 0;
      panels().forEach((panel) => panel.widgets("org.kde.plasma.systemtray").forEach((tray) => {
        trays++;
        tray.currentConfigGroup = ["Applets"];
        Array.from(tray.configGroups).forEach((id) => {
          tray.currentConfigGroup = ["Applets", id];
          if (tray.readConfig("plugin") != "org.kde.plasma.battery") return;
          tray.currentConfigGroup = ["Applets", id, "Configuration", "General"];
          tray.writeConfig("showPercentage", true);
          configured++;
        });
      }));
      print(trays > 0 && configured >= trays ? "ready" : "waiting");
    '';
    # The tray adds the battery applet asynchronously, once it sees PowerDevil on
    # D-Bus, so retry for up to 10 s. If it never shows up, the last test fails
    # and plasma-manager runs the script again at the next login.
    postCommands = ''
      tray_ready=0
      for _ in $(seq 20); do
        if qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
          "$(cat ${config.xdg.dataHome}/plasma-manager/data/desktop_script_tray_battery.js)" | grep -q ready; then
          tray_ready=1
          break
        fi
        sleep 0.5
      done
      [ "$tray_ready" -eq 1 ]
    '';
  };
}
