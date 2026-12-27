{
  pkgs,
  lib,
  ...
}: let
  dictionaries = with pkgs.hunspellDicts; [
    pl_PL
    en_GB-large
  ];
in {
  home.packages = [pkgs.hunspell] ++ dictionaries;

  home.sessionVariables = {
    DICPATH = lib.concatMapStringsSep ":" (dict: "${dict}/share/hunspell") dictionaries;
    DICTIONARY = "pl_PL,en_GB";
  };
}
