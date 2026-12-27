{
  pkgs,
  display,
}: let
  laptop = {
    monitorspec = {
      connector = "eDP-1";
      vendor = "EDO";
      product = "EF10QBC64.C";
      serial = "0x00000000";
    };
    mode = {
      inherit (display) width height;
      rate = 165.001;
    };
  };

  external = {
    monitorspec = {
      connector = "HDMI-1";
      vendor = "HPN";
      product = "HP E243i";
      serial = "6CM9240TQ1";
    };
    mode = {
      width = 1920;
      height = 1200;
      rate = 59.95;
    };
  };

  # For 2560x1600 mutter only offers 1.0, 1.25, 1.333, 1.667 and 2.0, so
  # Plasma's 1.35 is not available.
  laptopScale = 1.25;
in
  (pkgs.formats.xml {}).generate "monitors.xml" {
    monitors = {
      "@version" = "2";
      configuration = [
        {
          layoutmode = "logical";
          logicalmonitor = {
            x = 0;
            y = 0;
            scale = laptopScale;
            primary = "yes";
            monitor = laptop;
          };
        }
        {
          layoutmode = "logical";
          logicalmonitor = [
            {
              x = 0;
              y = 0;
              scale = laptopScale;
              primary = "yes";
              monitor = laptop;
            }
            {
              x = 2048;
              y = 80;
              scale = 1;
              monitor = external;
            }
          ];
        }
      ];
    };
  }
