# Redirect tool caches, state and configs into XDG directories (xdg-ninja).
{config, ...}: {
  home.sessionVariables = {
    ANDROID_USER_HOME = "${config.xdg.dataHome}/android";
    ANDROID_AVD_HOME = "${config.xdg.dataHome}/android/avd";
    HISTFILE = "${config.xdg.stateHome}/bash/history";
    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    CUDA_CACHE_PATH = "${config.xdg.cacheHome}/nv";
    DOTNET_CLI_HOME = "${config.xdg.dataHome}/dotnet";
    NUGET_PACKAGES = "${config.xdg.cacheHome}/NuGetPackages";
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

  # Bash and Python do not create the directory of their history file.
  systemd.user.tmpfiles.rules = [
    "d ${config.xdg.stateHome}/bash 0700 - - -"
    "d ${config.xdg.stateHome}/python 0700 - - -"
  ];

  home.sessionVariablesExtra = ''
    export NPM_CONFIG_TMP="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/npm"
  '';
}
