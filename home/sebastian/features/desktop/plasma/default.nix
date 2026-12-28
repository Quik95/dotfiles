{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../common
    ./appearance.nix
    ./baloo.nix
    ./behavior.nix
    ./dolphin.nix
    ./kdeconnect.nix
    ./locale.nix
    ./monitors.nix
    ./nekors.nix
    ./panel.nix
    ./plasmoids
  ];

  desktop = "plasma";

  programs.plasma = {
    enable = true;
    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";
  };

  home.packages = [pkgs.kdePackages.kcalc];

  # The NVIDIA driver's hardware cursor plane glitches for a frame or two on
  # every cursor shape change. KWin runs as plasma-kwin_wayland.service, so
  # the variable has to reach the systemd user manager (environment.d), not
  # just login shells as home.sessionVariables would.
  systemd.user.sessionVariables = lib.mkIf config.nixfiles.hardware.nvidia.enable {
    KWIN_FORCE_SW_CURSOR = "1";
  };
}
