let
  env = import ../../../shared/env.nix;
in {
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    use-xdg-base-directories = true;
  };

  nix.extraOptions = ''
    trusted-users = root ${env.username}
    extra-substituters = https://devenv.cachix.org https://cache.numtide.com
    extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw= niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=
  '';

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 5d --keep 3";
    flake = "${env.homeDirectory}/Documents/dotfiles";
  };

  programs.nix-index-database.comma.enable = true;
}
