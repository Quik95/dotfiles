{
  lib,
  pkgs,
  ...
}: let
  # devenv 2.4.0 builds its Nix 2.35 fork with the nixComponents_git packaging, whose
  # libgit2 2.0 the fork does not support. https://github.com/NixOS/nixpkgs/pull/607650
  fixed = pkgs.devenv.override {
    nixVersions =
      pkgs.nixVersions
      // {
        nixComponents_git = pkgs.nixVersions.nixComponents_2_35;
      };
  };
  # Expires on a new devenv version, or once nixpkgs has the fix and the override is a no-op.
  needsFix = pkgs.devenv.version == "2.4.0" && pkgs.devenv.drvPath != fixed.drvPath;
in {
  programs.devenv = {
    enable = true;
    package =
      if needsFix
      then fixed
      else pkgs.devenv;
  };

  warnings =
    lib.optional (!needsFix)
    "The devenv libgit2 override has expired; remove it from home/sebastian/features/dev/devenv.nix.";
}
