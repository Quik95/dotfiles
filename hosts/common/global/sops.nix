{
  # System-level key (root-owned); HM uses a separate user-level key
  # at $XDG_CONFIG_HOME/sops/age/keys.txt (see home/sebastian/global/sops.nix)
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
}
