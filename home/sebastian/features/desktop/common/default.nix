# Graphical session features independent of the desktop environment.
{pkgs, ...}: {
  imports = [
    ./default-apps.nix
    ./spellcheck.nix
    ./terminal-emulators
  ];

  home.sessionVariables.NIXOS_OZONE_WL = 1;

  home.packages = with pkgs; [
    resources
    appimage-run

    # Global fallback for Nerd Fonts icons; keep the existing text fonts.
    nerd-fonts.symbols-only
  ];
}
