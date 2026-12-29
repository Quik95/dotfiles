let
  username = "sebastian";
  homeDirectory = "/home/${username}";
in {
  inherit username homeDirectory;
  fullName = "Sebastian Bartoszewicz";
  dotfilesDirectory = "${homeDirectory}/Documents/dotfiles";

  # English interface with Polish formats.
  locale = {
    language = "en_US.UTF-8";
    formats = {
      LC_ADDRESS = "pl_PL.UTF-8";
      LC_IDENTIFICATION = "pl_PL.UTF-8";
      LC_MEASUREMENT = "pl_PL.UTF-8";
      LC_MONETARY = "pl_PL.UTF-8";
      LC_NAME = "pl_PL.UTF-8";
      LC_NUMERIC = "pl_PL.UTF-8";
      LC_PAPER = "pl_PL.UTF-8";
      LC_TELEPHONE = "pl_PL.UTF-8";
      LC_TIME = "pl_PL.UTF-8";
    };
  };

  editor = "nvim";
  visual = "nvim";
  terminal = "ghostty";
  pager = "bat";
  browser = "firefox";
  searchEngines = import ./search-engines.nix;
  phoneDeviceId = "509f37abcafb46e6bb3dde9fc301c07d";
}
