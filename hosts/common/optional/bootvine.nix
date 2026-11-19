{
  inputs,
  lib,
  pkgs,
  ...
}: let
  # Use upstream main until nixpkgs ships a release newer than 0.1.4.
  useMain = !(lib.versionOlder "0.1.4" pkgs.bootvine.version);
in {
  imports = [inputs.bootvine.nixosModules.default];

  services.bootvine = {
    enable = true;
    package =
      if useMain
      then inputs.bootvine.packages.${pkgs.stdenv.hostPlatform.system}.default
      else pkgs.bootvine;
  };

  warnings = lib.optional (!useMain) "bootvine: nixpkgs now ships ${pkgs.bootvine.version}; the main override is disabled, remove useMain and the temporary package selection in hosts/common/optional/bootvine.nix.";

  # Keep pre-bootvine kernel messages to errors so they don't clutter the screen.
  boot.consoleLogLevel = 3;
}
