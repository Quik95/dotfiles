{env, ...}: {
  home.sessionVariables = {
    BROWSER = env.browser;
    VISUAL = env.visual;
    EDITOR = env.editor;
    PAGER = env.pager;
    TERMINAL = env.terminal;
    NH_FLAKE = env.dotfilesDirectory;

    NIXPKGS_ALLOW_UNFREE = 1;
  };
}
