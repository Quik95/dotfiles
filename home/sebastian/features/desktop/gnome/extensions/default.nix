{
  pkgs,
  lib,
  inputs,
  ...
}: let
  customPkgs = import ./packages.nix {inherit pkgs lib;};
  inherit
    (customPkgs)
    gcampaxFromBundle
    gcampaxExtension
    compactSystemMonitor
    storedDisplaySwitcher
    ;

  # Blur my Shell 75 added popup blur, on by default. Without a blur effect
  # that supports rounded corners (rounded-blur-found=false; GNOME 51's
  # Shell.BlurEffect has none either) it paints a square blurred box behind
  # the rounded quick settings and menus. Keep it off only on 75: any other
  # version turns it back on and a warning asks to check the corners.
  popupBlurBroken = pkgs.gnomeExtensions.blur-my-shell.version == "75";

  extensions = with pkgs.gnomeExtensions; [
    {
      pkg = activate-window-by-title;
      enabled = false;
    }
    {
      pkg = inputs.gnome-ai-usage.packages.${pkgs.stdenv.hostPlatform.system}.default;
      enabled = true;
      dconfPath = "ai-usage";
      settings = {
        # Same as the Plasma widget had: both providers fetched and pinned,
        # polled every minute.
        enabled-providers = ["claude" "openai"];
        panel-providers = ["claude" "openai"];
        poll-interval = lib.hm.gvariant.mkUint32 60;
        show-overview = false;
        show-spend = false;
      };
    }
    {
      pkg = appindicator;
      enabled = true;
    }
    {
      pkg = bluetooth-quick-connect;
      enabled = true;
      dconfPath = "bluetooth-quick-connect";
      settings = {
        keep-menu-on-toggle = true;
        show-battery-value-on = true;
      };
    }
    {
      pkg = brightness-control-using-ddcutil;
      enabled = true;
      dconfPath = "display-brightness-ddcutil";
      settings = {
        # As its own panel button the extension inserts itself at index 0 of the
        # right box, exactly like system-monitor, so their relative order depends
        # on which one happens to be enabled first. Living in the Quick Settings
        # indicator cluster instead keeps it right of the resource monitor for
        # good, and position-system-indicator pins it to the end of that cluster.
        button-location = 1;
        position-system-indicator = 15.0;
      };
    }
    {
      pkg = blur-my-shell;
      enabled = true;
      dconfPath = "blur-my-shell/popup";
      settings.blur = !popupBlurBroken;
    }
    {
      pkg = caffeine;
      enabled = true;
      dconfPath = "caffeine";
      settings = {
        show-notifications = false;
      };
    }
    {
      pkg = clipboard-indicator;
      enabled = true;
    }
    {
      pkg = dash-to-panel;
      enabled = true;
    }
    {
      pkg = fullscreen-hot-corner;
      enabled = true;
    }
    {
      pkg = gsconnect;
      enabled = true;
    }
    {
      pkg = just-perfection;
      enabled = true;
      dconfPath = "just-perfection";
      settings = {
        activities-button = false;
        search = false;
        workspace-wrap-around = false;
        window-demands-attention-focus = true;
        # Stored as pixels + 1 (0 keeps the shell's default padding), so 5 means
        # 4px per side, which closes the wide gaps between top-bar buttons.
        panel-button-padding-size = 5;
        background-menu = false;
        window-preview-caption = false;
        workspace-switcher-should-show = true;
        workspace-switcher-size = 15;
      };
    }
    {
      pkg = gcampaxExtension "launch-new-instance" launch-new-instance;
      enabled = true;
    }
    {
      # Dash to Panel draws its own panel on every monitor.
      pkg = multi-monitor-bar;
      enabled = false;
      dconfPath = "multi-monitors-bar";
      settings = {
        show-panel = true;
        show-activities = false;
        show-date-time = true;
        show-indicator = false;
        show-overview-on-extended-monitors = false;
        show-dock-on-extended-monitors = false;
      };
    }
    {
      pkg = random-wallpaper;
      enabled = false;
    }
    {
      pkg = gcampaxExtension "drive-menu" removable-drive-menu;
      enabled = true;
    }
    {
      pkg = smile-complementary-extension;
      enabled = true;
    }
    {
      pkg = compactSystemMonitor;
      enabled = true;
    }
    {
      pkg = storedDisplaySwitcher;
      enabled = true;
    }
  ];

  enabledExtensions = lib.filter (ext: ext.enabled) extensions;

  mkDconfSettings = exts:
    lib.foldl' (
      acc: ext:
        if ext ? "settings" && ext ? "dconfPath"
        then acc // {"org/gnome/shell/extensions/${ext.dconfPath}" = ext.settings;}
        else acc
    ) {}
    exts;
in {
  imports = [
    ./dash-to-panel.nix
    ./gsconnect.nix
  ];

  warnings =
    lib.optional (!gcampaxFromBundle) "extensions: GNOME Shell is now ${pkgs.gnome-shell.version}; the gcampax extensions come from extensions.gnome.org again, remove `gcampaxFromBundle`/`gcampaxExtension`."
    ++ lib.optional (!popupBlurBroken) "extensions: Blur my Shell is now ${pkgs.gnomeExtensions.blur-my-shell.version} and popup blur is back on; if quick settings show no square box behind them, remove `popupBlurBroken` and the blur-my-shell/popup setting.";

  dconf.settings =
    mkDconfSettings enabledExtensions
    // {
      "org/gnome/shell" = {
        disable-user-extensions = false;
        disabled-extensions = [];
        enabled-extensions = lib.map (ext: ext.pkg.extensionUuid) enabledExtensions;
      };
    };

  home.packages = (lib.map (ext: ext.pkg) enabledExtensions) ++ [pkgs.ddcutil];
}
