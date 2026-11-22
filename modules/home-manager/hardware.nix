{lib, ...}: {
  options.nixfiles.hardware.nvidia = {
    enable = lib.mkEnableOption "NVIDIA GPU workarounds in Home Manager modules";
  };
}
