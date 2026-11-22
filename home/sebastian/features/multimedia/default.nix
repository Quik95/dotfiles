{pkgs, ...}: {
  imports = [
    ./foliate.nix
    ./mpv
    ./picard
    ./rsgain.nix
    ./synclyrics.nix
    ./yt-dlp.nix
  ];

  home.packages = [
    pkgs.ffmpeg-full
  ];
}
