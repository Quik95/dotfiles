# Base for graphical hosts, independent of the desktop environment.
{pkgs, ...}: let
  env = import ../../../shared/env.nix;
in {
  environment.variables.TERMINAL = env.terminal;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  # Firmware updates via LVFS
  services.fwupd.enable = true;

  services.printing.enable = false;

  services.flatpak.enable = true;

  # MTP stuff
  services.gvfs.enable = true;

  # https://github.com/NixOS/nixpkgs/issues/149812
  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
  '';

  hardware.opentabletdriver = {
    enable = false;
    daemon.enable = true;
  };

  environment.systemPackages = with pkgs; [
    ghostty
    gparted
    ntfs3g
    wl-clipboard
    iw
    wirelesstools
    powerline-fonts
    fastfetch
    usbutils
  ];
}
