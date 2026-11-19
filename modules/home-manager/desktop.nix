{lib, ...}: {
  options.desktop = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum ["plasma" "gnome"]);
    default = null;
    description = ''
      Desktop environment the host runs; set by features/desktop/{plasma,gnome}.
      Must match the NixOS module imported from hosts/common/optional.
    '';
  };
}
