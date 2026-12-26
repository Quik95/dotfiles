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

      maxCount = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Largest number of displays used at once, including the built-in one.";
      };
    };
  };
}
