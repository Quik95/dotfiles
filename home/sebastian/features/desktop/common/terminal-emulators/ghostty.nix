{
  config,
  lib,
  ...
}: let
  isPlasma = config.desktop == "plasma";
in {
  # Ghostty's `+ssh` installs terminfo on the remote and forwards TERM_PROGRAM/COLORTERM.
  # Only wrap inside Ghostty; other terminals (kitty) keep plain ssh.
  programs.fish.functions.ssh = {
    wraps = "ssh";
    body = ''
      if test "$TERM_PROGRAM" = ghostty
        ghostty +ssh -- $argv
      else
        command ssh $argv
      end
    '';
  };

  programs.plasma.shortcuts = lib.mkIf isPlasma {
    "com.mitchellh.ghostty"."CTRL+grave" = "Ctrl+`";
  };

  stylix.targets.ghostty.enable = true;

  # GTK's GPU occlusion culling is a suspect for tab bar corruption:
  # https://gitlab.gnome.org/GNOME/gtk/-/work_items/8523
  # Workaround from https://gitlab.gnome.org/GNOME/gtk/-/work_items/8260
  xdg.configFile."systemd/user/app-com.mitchellh.ghostty.service.d/gsk.conf".text = ''
    [Service]
    Environment=GSK_GPU_DISABLE=occlusion
  '';

  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    installBatSyntax = true;
    systemd.enable = true;
    settings = {
      app-notifications = "no-clipboard-copy,config-reload";
      clipboard-trim-trailing-spaces = true;
      confirm-close-surface = false;
      copy-on-select = "none";
      scrollback-limit-bytes = "unlimited";
      fullscreen = false;
      keybind = [
        "ctrl+backspace=text:\\x17"
        "global:ctrl+backquote=toggle_quick_terminal"
      ];
      link-previews = true;
      link-url = true;
      linux-cgroup = "always";
      maximize = true;
      notify-on-command-finish = "unfocused";
      notify-on-command-finish-after = "30s";
      quit-after-last-window-closed = false;
      quick-terminal-screen = "mouse";
      quick-terminal-size = "90%, 96%";
      resize-overlay = "always";
      selection-clear-on-copy = true;
      unfocused-split-opacity = 0.8;
      window-decoration = true;
      window-inherit-working-directory = true;
      window-padding-balance = true;
      window-save-state = "always";
      window-subtitle = "working-directory";
      window-theme = "ghostty";
    };
  };
}
