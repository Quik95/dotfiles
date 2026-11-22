{
  config,
  lib,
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

  nixfiles.hardware.nvidia.enable = true;

  # Native 2560x1600 panel; default mpv cap is 1080p.
  programs.mpv.config.ytdl-format = "(bestvideo[height<=1600][vcodec*=h264]+bestaudio)/(bestvideo[height<=1600][vcodec!*=vp9]+bestaudio)/(bestvideo[height<=1600]+bestaudio)/best[height<=1600]";

  programs.plasma.input.touchpads = lib.mkIf (config.desktop == "plasma") [
    {
      name = "FTCS0038:00 2808:0106 Touchpad";
      vendorId = "2808";
      productId = "0106";
      naturalScroll = true;
    }
  ];
}
