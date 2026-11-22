{
  lib,
  pkgs,
  ...
}: {
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    package = lib.mkDefault (
      pkgs.steam.override {
        extraEnv = {
          MANGOHUD = true;
        };
      }
    );
  };

  programs.gamescope = {
    enable = true;
    # Work around nixpkgs#523200: capSysNice currently installs a setuid
    # bubblewrap wrapper, which breaks Steam's runtime sandbox.
    capSysNice = false;
  };
}
