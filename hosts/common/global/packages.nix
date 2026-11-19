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
    powershell
    ripgrep
    shellcheck
    shfmt

    # misc
    fastfetch
    wget
    jq
    sqlite
    ouch
    mtr
    file
    usbutils

    # nix stuff
    nixd
    alejandra
    nix-output-monitor
    nvd
    nurl
    hydra-check
  ];
}
