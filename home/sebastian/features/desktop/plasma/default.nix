{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    inputs.neko-rs.homeModules.nekors

    ../common
    ./appearance.nix
    ./baloo.nix
    ./behavior.nix
    ./dolphin.nix
    ./kdeconnect.nix
    ./locale.nix
    ./panel.nix
    ./plasmoids
  ];

  desktop = "plasma";

  # nekors draws through zwlr_layer_shell_v1, which mutter does not implement,
  # and it is fed cursor positions by a KWin script (Plugins.nekorsEnabled in
  # ./behavior.nix).
  services.nekors = {
    enable = true;
    extraArgs = ["--scale" "1"];
  };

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
