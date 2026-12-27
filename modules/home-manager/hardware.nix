{lib, ...}: {
  options.nixfiles.hardware = {
    nvidia = {
      enable = lib.mkEnableOption "NVIDIA GPU workarounds in Home Manager modules";
    };

    display = {
      width = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1920;
        description = "Horizontal resolution of the primary display in pixels.";
      };

      height = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1080;
        description = "Vertical resolution of the primary display in pixels.";
      };

      scale = lib.mkOption {
        type = lib.types.numbers.positive;
        default = 1;
        description = "Scale of the primary display. The desktop keeps the actual scale as runtime state, so update this after changing it there.";
      };

      maxCount = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Largest number of displays used at once, including the built-in one.";
      };

      monitorsXml = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Mutter monitors.xml with the layout, modes and scales GNOME restores; null leaves the layout to mutter.";
      };
    };
  };
}
