{
  config,
  lib,
  ...
}: {
  config = {
    # Source trees (including decompiled sources) flood the content index with
    # unique tokens; baloo_file_extractor grew past 3 GiB of heap on them.
    programs.plasma.configFile.baloofilerc.General."exclude folders" = "${config.home.homeDirectory}/Projects/";
  };
}
