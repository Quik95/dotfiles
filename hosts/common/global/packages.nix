{pkgs, ...}: {
  programs.fish.enable = true;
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
