# Home Manager config shared by every host.
{
  pkgs,
  inputs,
  outputs,
  ...
}: let
  env = import ../../../shared/env.nix;
in {
  imports =
    [
      inputs.sops-nix.homeManagerModules.sops
      inputs.stylix.homeModules.stylix
      # Always imported: modules outside features/desktop/plasma set programs.plasma.* under mkIf.
      inputs.plasma-manager.homeModules.plasma-manager

      ./env-vars.nix
      ./sops.nix
      ./stylix.nix
      ../features/cli
    ]
    ++ builtins.attrValues outputs.homeManagerModules;

  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";

  home = {
    inherit (env) username homeDirectory;
    stateVersion = "24.11";
    preferXdgDirectories = true;
  };

  home.packages = with pkgs; [
    fortune
    ffmpeg-full
    tokei
    fselect
    just
    git-absorb
    mask
    mprocs
    kondo
    powershell

    lm_sensors
    smartmontools

    sops
  ];
}
