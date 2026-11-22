# Base for graphical hosts, independent of the desktop environment.
{
  pkgs,
  env,
  ...
}: {
  environment.variables.TERMINAL = env.terminal;

  programs.dconf.enable = true;

  xdg.portal.enable = true;

  services.xserver.autoRepeatDelay = 200;
  services.xserver.autoRepeatInterval = 15;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  # Firmware updates via LVFS
  services.fwupd.enable = true;

  services.flatpak.enable = true;

  # MTP stuff
  services.gvfs.enable = true;

  # https://github.com/NixOS/nixpkgs/issues/149812
  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
  '';

  environment.systemPackages = with pkgs; [
    gparted
    ntfs3g
    wl-clipboard
    powerline-fonts
    fastfetch
    usbutils
  ];
}
