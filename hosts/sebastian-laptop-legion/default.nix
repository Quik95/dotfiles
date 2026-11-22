{
  lib,
  pkgs,
  env,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ./gpu.nix
    ./joystick-overrides.nix
    ./sleep.nix
    ./swap.nix

    ../common/global
    ../common/users/sebastian

    ../common/optional/desktop/plasma
    ../common/optional/networking/networkmanager.nix
    ../common/optional/networking/wifi-manager.nix
    ../common/optional/networking/wireless.nix
    ../common/optional/storage/btrfs.nix
    ../common/optional/storage/snapper.nix
    ../common/optional/storage/ssd.nix

    ../common/optional/ananicy.nix
    ../common/optional/bluetooth.nix
    ../common/optional/bootvine.nix
    ../common/optional/comma.nix
    ../common/optional/dev-tools.nix
    ../common/optional/keyd.nix
    ../common/optional/laptop-power.nix
    ../common/optional/pipewire.nix
    ../common/optional/podman.nix
    ../common/optional/steam.nix
  ];

  fileSystems."/".options = ["compress=zstd"];
  fileSystems."/home".options = ["compress=zstd"];

  programs.nh.flake = "${env.homeDirectory}/Documents/dotfiles";

  networking.hostName = "sebastian-laptop-legion";
  networking.networkmanager.ethernet.macAddress = "38:a7:46:3b:16:ed";
  networking.networkmanager.ensureProfiles.profiles = {
    plus-rpB8.connection.interface-name = "wlp4s0";
    tcl-2pt7.connection.interface-name = "wlp4s0";
  };

  hardware.i2c.enable = true;
  nixfiles.power.lenovo-conservation = {
    enable = true;
    mode = 1;
  };

  programs.steam.package = lib.mkDefault (
    pkgs.steam.override {
      extraEnv = {
        MANGOHUD = true;
      };
    }
  );

  system.stateVersion = "24.11";
}
