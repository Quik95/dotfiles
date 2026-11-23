{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    imagemagick
    nix-output-monitor
    ouch
    shellcheck
    shfmt
    sqlite
  ];
}
