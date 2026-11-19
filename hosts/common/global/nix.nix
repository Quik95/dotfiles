let
  env = import ../../../shared/env.nix;
in {
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    use-xdg-base-directories = true;
  };

  nix.extraOptions = ''
    trusted-users = root ${env.username}
  '';

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 5d --keep 3";
  };
}
