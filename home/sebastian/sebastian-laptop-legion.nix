{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./global
    ./features/ai
    ./features/browsers
    ./features/desktop/plasma
    ./features/dev
    ./features/flatpak.nix
    ./features/ide
    ./features/maestral.nix
    ./features/mangohud.nix
    ./features/multimedia
  ];

  nixfiles.hardware = {
    nvidia.enable = true;
    display = {
      width = 2560;
      height = 1600;
      maxCount = 2;
      scale = 1.35;
      monitorsXml = import ./sebastian-laptop-legion/monitors.nix {
        inherit pkgs;
        inherit (config.nixfiles.hardware) display;
      };
    };
  };

  programs.btop.settings.disks_filter = "/home /swap";

  programs.plasma.input.touchpads = lib.mkIf (config.desktop == "plasma") [
    {
      name = "FTCS0038:00 2808:0106 Touchpad";
      vendorId = "2808";
      productId = "0106";
      naturalScroll = true;
    }
  ];
}
