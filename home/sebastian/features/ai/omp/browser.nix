{
  config,
  lib,
  pkgs,
  ...
}: let
  profile = "${config.xdg.stateHome}/omp-browser/profile";
  # Puppeteer's downloaded Chromium is not patched for NixOS; use nixpkgs Chromium.
  # omp exposes no profile setting; the trailing switch wins over omp's own
  # --user-data-dir, so every launch reuses one persistent profile.
  browser = pkgs.writeShellScript "omp-browser" ''
    ${pkgs.coreutils}/bin/mkdir -p -- ${lib.escapeShellArg profile}
    exec ${lib.getExe pkgs.chromium} "$@" --user-data-dir=${lib.escapeShellArg profile}
  '';
in {
  nixfiles.omp = {
    wrapperArgs = ["--set-default" "PUPPETEER_EXECUTABLE_PATH" "${browser}"];
    settings.browser = {
      headless = false;
      freezeOnTurnEnd = false;
      idleCloseSec = 0;
    };
  };
}
