{pkgs, ...}: {
  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-console
    gnome-contacts
    gnome-maps
    gnome-music
    gnome-system-monitor
    gnome-tour
    gnome-weather
    showtime
    snapshot
    yelp
  ];
}
