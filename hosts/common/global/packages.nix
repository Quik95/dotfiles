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
    btop
    fd
    neovim
    ripgrep

    # misc
    wget
    jq
    mtr
    file
  ];
}
