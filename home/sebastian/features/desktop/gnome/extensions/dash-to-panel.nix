{
  config,
  lib,
  ...
}: let
  monitorIndexes = map toString (lib.range 0 (config.nixfiles.hardware.display.maxCount - 1));
in {
  dconf.settings."org/gnome/shell/extensions/dash-to-panel" = {
    # Global fallback for every monitor; per-monitor panel-positions stays
    # empty so it applies to the laptop panel and the HDMI one alike.
    panel-position = "TOP";
    # Global fallback like panel-position; the default 48px is much taller
    # than the stock GNOME bar.
    panel-size = 32;
    # Pinned favorite launchers first, then one button per open window
    # with its title.
    group-apps = false;
    show-favorites = true;
    # Each monitor's taskbar lists only the windows on that monitor.
    isolate-monitors = true;
    # Dash to Panel hides the overview dash by default; keep the stock one
    # in the overview as well.
    stockgs-keep-dash = true;
    # Middle click closes that one window, like a browser tab: with
    # group-apps off, QUIT deletes only the clicked window. Shift+middle
    # still launches a new instance.
    middle-click-action = "QUIT";
    # Window list top-left, clock centered, every indicator box on the
    # right, matching the stock bar. Keyed by monitor index;
    # Dash to Panel falls back to the index when no serial entry
    # exists.
    panel-element-positions = builtins.toJSON (lib.genAttrs monitorIndexes (_: [
      {
        element = "showAppsButton";
        visible = false;
        position = "stackedTL";
      }
      {
        element = "activitiesButton";
        visible = false;
        position = "stackedTL";
      }
      {
        element = "taskbar";
        visible = true;
        position = "stackedTL";
      }
      {
        element = "dateMenu";
        visible = true;
        position = "centerMonitor";
      }
      {
        element = "leftBox";
        visible = true;
        position = "stackedBR";
      }
      {
        element = "centerBox";
        visible = true;
        position = "stackedBR";
      }
      {
        element = "rightBox";
        visible = true;
        position = "stackedBR";
      }
      {
        element = "systemMenu";
        visible = true;
        position = "stackedBR";
      }
      {
        element = "desktopButton";
        visible = false;
        position = "stackedBR";
      }
    ]));
  };
}
