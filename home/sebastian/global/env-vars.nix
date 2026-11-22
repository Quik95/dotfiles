{
  config,
  env,
  ...
}: {
  home.sessionVariables = {
    BROWSER = env.browser;
    VISUAL = env.visual;
    EDITOR = env.editor;
    PAGER = env.pager;
    TERMINAL = env.terminal;
    NH_FLAKE = "${config.home.homeDirectory}/Documents/dotfiles";

    NIXPKGS_ALLOW_UNFREE = 1;
  };
}
