# Single source of the monitor layout for both Plasma and GNOME.
{
  nixfiles.hardware.display = {
    monitors = {
      laptop = {
        width = 2560;
        height = 1600;
        refreshRate = 165.001;
        # For 2560x1600 mutter only offers 1.0, 1.25, 1.333, 1.667 and 2.0.
        scale = {
          plasma = 1.35;
          gnome = 1.25;
        };
        # The panel reports a different EDID and connector depending on which
        # GPU drives it.
        identities = [
          {
            connector = "eDP-1";
            vendor = "EDO";
            product = "EF10QBC64.C";
          }
          {
            connector = "eDP-2";
            vendor = "EDO";
            product = "LEN151WQXGA";
          }
        ];
      };

      hp = {
        width = 1920;
        height = 1200;
        refreshRate = 59.95;
        identities = [
          {
            connector = "HDMI-A-1";
            vendor = "HPN";
            product = "HP E243i";
            serial = "6CM9240TQ1";
          }
        ];
      };

      dell = {
        width = 2560;
        height = 1440;
        refreshRate = 59.951;
        scale = {
          plasma = 1.2;
          gnome = 1.25;
        };
        identities = [
          {
            connector = "HDMI-A-1";
            vendor = "DEL";
            product = "DELL U2520D";
            serial = "81LV823";
          }
        ];
      };
    };

    layouts = [
      {primary = "laptop";}
      {
        primary = "laptop";
        secondary = {
          monitor = "hp";
          side = "right";
          align = "end";
        };
      }
      {
        primary = "laptop";
        secondary = {
          monitor = "dell";
          side = "above";
        };
      }
    ];
  };
}
