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
    };
  };
}
