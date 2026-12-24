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
    capSysNice = false;
  };
}
