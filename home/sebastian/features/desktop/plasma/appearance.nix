{
  config,
  pkgs,
  ...
}: let
  purpleRainAccent = "128,91,181";

  oxygen = pkgs.kdePackages.oxygen.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./patches/oxygen-splash-bottom-rect.patch];
  });

  # plasma-manager leaves keys behind once they are no longer declared, so each
  # theme sets the same options and switching back restores every one of them.
  themes = {
    breeze = {
      theme = "breeze-dark";
      colorScheme = "BreezeDark";
      iconTheme = "breeze";
      cursor.theme = "breeze_cursors";
      soundTheme = "ocean";
      widgetStyle = "Breeze";
      splashScreen.theme = "org.kde.breeze.desktop";
      windowDecorations = {
        library = "org.kde.breeze";
        theme = "Breeze";
      };
    };
    oxygen = {
      theme = "oxygen";
      colorScheme = "OxygenDark";
      iconTheme = "oxygen";
      cursor.theme = "Oxygen_Black";
      soundTheme = "oxygen";
      widgetStyle = "oxygen";
      splashScreen.theme = "org.kde.oxygen";
      windowDecorations = {
        library = "org.kde.oxygen";
        theme = "Oxygen";
      };
    };
  };
in {
  stylix.targets.kde.enable = false;

  home.packages = [
    oxygen
    pkgs.kdePackages.oxygen-icons
    pkgs.kdePackages.oxygen-sounds
  ];

  # plasma-manager sets the wallpaper once, on the screens connected at that
  # moment; a screen first seen later gets Plasma's default. Repeat it at login.
  # `runAlways` on the desktop script itself would recreate the panels every time.
  programs.plasma.startup.startupScript.wallpaper_new_screens = {
    priority = 4;
    runAlways = true;
    text = ''
      qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
        "$(cat ${config.xdg.dataHome}/plasma-manager/data/desktop_script_wallpaper_potd.js)"
    '';
  };

  programs.plasma = {
    workspace =
      themes.oxygen
      // {
        clickItemTo = "select";
        wallpaperPictureOfTheDay.provider = "bing";
      };

    fonts = {
      general = {
        family = "Noto Sans";
        pointSize = 10;
      };
      fixedWidth = {
        family = "Hack";
        pointSize = 10;
      };
      small = {
        family = "Noto Sans";
        pointSize = 8;
      };
      toolbar = {
        family = "Noto Sans";
        pointSize = 10;
      };
      menu = {
        family = "Noto Sans";
        pointSize = 10;
      };
      windowTitle = {
        family = "Noto Sans";
        pointSize = 10;
      };
    };

    configFile.kdeglobals = {
      KDE = {
        SingleClick = false;
      };
      General = {
        AccentColor = purpleRainAccent;
        LastUsedCustomAccentColor = purpleRainAccent;
        accentColorFromWallpaper = false;
      };
    };
  };
}
