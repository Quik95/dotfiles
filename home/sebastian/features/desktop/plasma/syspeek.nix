{
  lib,
  pkgs,
  sources,
  ...
}: let
  sysPeek = pkgs.stdenvNoCC.mkDerivation {
    inherit (sources.syspeek) pname version src;
    dontBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/plasma/plasmoids/com.pras.syspeek"
      cp -r ./* "$out/share/plasma/plasmoids/com.pras.syspeek/"
      runHook postInstall
    '';
  };
in {
  config = {
    home.packages = [sysPeek];
  };
}
