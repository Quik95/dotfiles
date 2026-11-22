{
  config,
  pkgs,
  ...
}: {
  home.packages = [pkgs.sops];

  sops = {
    # User-level key; NixOS system secrets use a separate root-owned key
    # at /var/lib/sops-nix/key.txt (see hosts/common/global/sops.nix)
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";

    secrets.sudo-password = {
      sopsFile = ../secrets/sudo-password.yaml;
      format = "yaml";
      mode = "0600";
    };
  };
}
