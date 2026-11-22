{config, ...}: let
  env = import ../../../shared/env.nix;
in {
  home.sessionVariables = {
    BROWSER = env.browser;
    VISUAL = env.visual;
    EDITOR = env.editor;
    PAGER = env.pager;
    TERMINAL = env.terminal;
    NH_FLAKE = "${config.home.homeDirectory}/Documents/dotfiles";

    NIXOS_OZONE_WL = 1;
    NIXPKGS_ALLOW_UNFREE = 1;

    # xdg-ninja
    ANDROID_USER_HOME = "${config.xdg.dataHome}/android";
    ANDROID_AVD_HOME = "${config.xdg.dataHome}/android/avd";
    HISTFILE = "${config.xdg.stateHome}/bash/history";
    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    CODEX_HOME = "${config.xdg.configHome}/codex";
    CLAUDE_CONFIG_DIR = env.claudeConfigDir config;
    CUDA_CACHE_PATH = "${config.xdg.cacheHome}/nv";
    DOTNET_CLI_HOME = "${config.xdg.dataHome}/dotnet";
    NUGET_PACKAGES = "${config.xdg.cacheHome}/NuGetPackages";
    GNUPGHOME = config.custom.gpg.homedirLocation;
    GRADLE_USER_HOME = "${config.xdg.dataHome}/gradle";
    GTK2_RC_FILES = "${config.xdg.configHome}/gtk-2.0/gtkrc";
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
    NPM_CONFIG_INIT_MODULE = "${config.xdg.configHome}/npm/config/npm-init.js";
    NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
    OMNISHARPHOME = "${config.xdg.configHome}/omnisharp";
    PULSE_COOKIE = "${config.xdg.configHome}/pulse/cookie";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python/history";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
  };

  home.sessionVariablesExtra = ''
    export NPM_CONFIG_TMP="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/npm"
  '';
}
