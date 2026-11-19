{pkgs, ...}: {
  programs.fish.enable = true;
  environment.shells = [
    pkgs.bashInteractive
    pkgs.fish
  ];
  users.defaultUserShell = pkgs.fish;

  environment.systemPackages = with pkgs; [
    git

    # terminal essentials
    bat
    btop
    fd
    fish
    neovim
    ripgrep
    shellcheck
    shfmt

    # misc
    wget
    jq
    sqlite
    ouch
    mtr
    file

    # nix stuff
    nix-output-monitor
    nvd
  ];
}
