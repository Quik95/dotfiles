{
  config,
  lib,
  ...
}: let
  isPlasma = (import ../../../shared/desktop.nix).desktop == "plasma";
in {
  config = lib.mkIf isPlasma {
    # Source trees (including decompiled sources) flood the content index with
    # unique tokens; baloo_file_extractor grew past 3 GiB of heap on them.
    programs.plasma.configFile.baloofilerc.General."exclude folders" = "${config.home.homeDirectory}/Projects/";
  };
}
