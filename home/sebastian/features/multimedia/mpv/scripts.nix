{
  config,
  pkgs,
  lib,
  ...
}: let
  isGnome = config.desktop == "gnome";
in {
  programs.mpv = {
    scripts = with pkgs.mpvScripts;
      [
        autoload
        autosubsync-mpv
        memo
        mpris
        mpv-playlistmanager
        quack
        reload
        sponsorblock-minimal
        thumbfast
        uosc
      ]
      ++ lib.optionals isGnome [
        inhibit-gnome
      ];

    scriptOpts = {
      autosubsync-mpv = {
        ffmpeg_path = "${pkgs.ffmpeg}/bin/ffmpeg";
        ffsubsync_path = "${pkgs.ffsubsync}/bin/ffsubsync";
        audio_subsync_tool = "ffsubsync";
      };
      memo = {
        H = "script-binding memo-history";
      };
      playlistmanager = {
        prefer_titles = "all";
        youtube_dl_executable = "${pkgs.yt-dlp}/bin/yt-dlp";
        resolve_url_titles = true;
      };
      reload = {
        demuxer_cache_timer_enabled = "no";
      };
    };
  };
}
