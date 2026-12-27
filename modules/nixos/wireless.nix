{lib, ...}: {
  options.nixfiles.networking.wireless.interface = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "wlp4s0";
    description = "Interface the shared Wi-Fi profiles are bound to; null lets NetworkManager use any.";
  };
}
