{
  xdg.configFile."ideavim/ideavimrc".source = ./ideavimrc;

  # Toolbox installs itself outside Nix; its login and "open in IDE" links use this scheme.
  xdg.mimeApps.defaultApplications."x-scheme-handler/jetbrains" = ["jetbrains-toolbox.desktop"];
}
