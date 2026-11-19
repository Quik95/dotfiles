{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  programs.gamescope = {
    enable = true;
    # Work around nixpkgs#523200: capSysNice currently installs a setuid
    # bubblewrap wrapper, which breaks Steam's runtime sandbox.
    capSysNice = false;
  };
}
