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
    ./features/multimedia
  ];

  nixfiles.hardware.nvidia.enable = true;

  programs.btop.settings.disks_filter = "/home /swap";

  programs.mangohud = {
    enable = true;
    settings = {
      position = "bottom-left";
      fps = true;
      frametime = true;
      gpu_stats = true;
      gpu_temp = true;
      vram = true;
      cpu_stats = true;
      cpu_temp = true;
      ram = true;
    };
  };

  programs.mpv.config = {
    # nvdec avoids a Vulkan hwdec decoder bug on the Legion's RTX 5050 that
    # corrupts frames (blocky macroblock artifacts); other hosts keep auto.
    hwdec = "nvdec";
    ytdl-format = "(bestvideo[height<=1600][vcodec*=h264]+bestaudio)/(bestvideo[height<=1600][vcodec!*=vp9]+bestaudio)/(bestvideo[height<=1600]+bestaudio)/best[height<=1600]";
  };

  programs.plasma.input.touchpads = lib.mkIf (config.desktop == "plasma") [
    {
      name = "FTCS0038:00 2808:0106 Touchpad";
      vendorId = "2808";
      productId = "0106";
      naturalScroll = true;
    }
  ];
}
