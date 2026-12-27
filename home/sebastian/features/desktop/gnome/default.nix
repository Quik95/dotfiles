{pkgs, ...}: {
  imports = [
    ../common
    ./appearance.nix
    ./behavior.nix
    ./extensions
    ./monitors.nix
    ./nautilus.nix
  ];

  desktop = "gnome";

  # required for the gnome-system-monitor extension to work
  home.packages = [pkgs.gnome-system-monitor];
}
