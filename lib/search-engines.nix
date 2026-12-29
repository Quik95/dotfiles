# Search engines shared by Firefox and Chrome. `alias` is typed as @alias in the
# address bar.
{
  wikipedia = {
    name = "Wikipedia (EN)";
    alias = "wen";
    icon = "https://mycroftproject.com/updateos.php/id0/wikipedia_en_ssl.ico";
    template = "https://en.wikipedia.org/wiki/Special:Search";
    queryParam = "search";
  };

  youtube = {
    name = "YouTube";
    alias = "yt";
    icon = "https://mycroftproject.com/updateos.php/id0/youtube.ico";
    template = "https://youtube.com/results";
    queryParam = "search_query";
  };

  home-manager-options = {
    name = "Home Manager Options";
    alias = "hm";
    icon = "https://home-manager-options.extranix.com/images/favicon.png";
    template = "https://home-manager-options.extranix.com";
    queryParam = "query";
    extraParams.release = "master";
  };

  mycroft-project = {
    name = "Mycroft Project";
    alias = "mycroft";
    icon = "https://mycroftproject.com/favicon.ico";
    template = "https://mycroftproject.com/search-engines.html";
    queryParam = "name";
  };

  arch-wiki = {
    name = "Arch Wiki";
    alias = "arch";
    icon = "https://mycroftproject.com/updateos.php/id0/archlinux_wiki_ssl.png";
    template = "https://wiki.archlinux.org/index.php/Special:Search";
    queryParam = "search";
    extraParams.go = "Go";
  };

  github = {
    name = "GitHub";
    alias = "git";
    icon = "https://mycroftproject.com/updateos.php/id0/github93het.ico";
    template = "https://github.com/search";
    queryParam = "q";
  };

  nixpkgs-unstable = {
    name = "NixOS Packages (unstable)";
    alias = "nix";
    icon = "https://mycroftproject.com/updateos.php/id0/nixpkgs-unstable-ver.ico";
    template = "https://search.nixos.org/packages";
    queryParam = "query";
    extraParams.channel = "unstable";
  };
}
