# Graphical session features independent of the desktop environment.
{pkgs, ...}: {
  imports = [
    ./default-apps.nix
    ./terminal-emulators
  ];

  home.packages = with pkgs; [
    resources
    appimage-run

    # Global fallback for Nerd Fonts icons; keep the existing text fonts.
    nerd-fonts.symbols-only
  ];
}
