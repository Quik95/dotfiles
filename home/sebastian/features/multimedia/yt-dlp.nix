{config, ...}: let
  height = toString config.nixfiles.hardware.display.height;
in {
  programs.yt-dlp = {
    enable = true;
    settings = {
      no-playlist = true;
      ignore-errors = true;
      sub-langs = "en.*,pl.*";
      write-sub = true;
      # Also used by mpv (ytdl-format = "ytdl").
      format = "(bestvideo[height<=${height}][vcodec*=h264]+bestaudio)/(bestvideo[height<=${height}][vcodec!*=vp9]+bestaudio)/(bestvideo[height<=${height}]+bestaudio)/best[height<=${height}]";
      cookies-from-browser = "firefox";
    };
  };
}
