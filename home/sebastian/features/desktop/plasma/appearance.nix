let
  purpleRainAccent = "128,91,181";
in {
  stylix.targets.kde.enable = false;

  programs.plasma = {
    workspace = {
      clickItemTo = "select";
      theme = "breeze-dark";
      colorScheme = "BreezeDark";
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
