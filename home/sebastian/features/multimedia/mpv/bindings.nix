{
  programs.mpv.bindings = {
    MOUSE_BTN0 = "ignore";
    MOUSE_BTN2 = "cycle pause";

    AXIS_UP = "ignore";
    AXIS_DOWN = "ignore";
    AXIS_LEFT = "ignore";
    AXIS_RIGHT = "ignore";

    RIGHT = "osd-msg-bar seek +5 relative+keyframes";
    LEFT = "osd-msg-bar seek -5 relative+keyframes";
    "SHIFT+RIGHT" = "osd-msg-bar seek +1 relative+exact";
    "SHIFT+LEFT" = "osd-msg-bar seek -1 relative+exact";
    "CTRL+RIGHT" = ''frame-step ; show-text "Frame: ''${estimated-frame-number} / ''${estimated-frame-count}"'';
    "CTRL+LEFT" = ''frame-back-step ; show-text "Frame: ''${estimated-frame-number} / ''${estimated-frame-count}"'';

    UP = "osd-msg-bar seek +30 relative+keyframes";
    DOWN = "osd-msg-bar seek -30 relative+keyframes";

    "ALT+RIGHT" = ''sub-seek +1 ; show-text "Sub Seek +1"'';
    "ALT+LEFT" = ''sub-seek -1 ; show-text "Sub Seek -1"'';

    "9" = ''add volume -2 ; show-text "Volume: ''${volume}"'';
    "0" = ''add volume +2 ; show-text "Volume: ''${volume}"'';

    "!" = "cycle ontop";

    "`" = "ignore";
    "~" = "ignore";
    SHARP = "ignore";
    "$" = "ignore";
    "%" = "ignore";
    "^" = "ignore";
    "&" = "ignore";
    "*" = "ignore";

    "[" = "add speed -0.1";
    "]" = "add speed +0.1";

    Q = "quit";

    i = "script-binding stats/display-stats";
    I = "script-binding stats/display-stats-toggle";

    s = "cycle sub";
    S = "cycle sub-visibility";

    f = ''cycle fullscreen ; show-text "Scale: ''${window-scale}"'';

    # n = "add audio-delay +0.10";
    # N = "add audio-delay -0.10";

    m = "add sub-delay +0.10";
    M = "add sub-delay -0.10";

    ESC = "set fullscreen no";
    SPACE = "cycle pause";
    ENTER = "show-progress";

    BS = "revert-seek";

    H = "script-binding memo-history";

    F1 = "script-binding commands/open";
    F12 = ''af toggle "lavfi=[loudnorm=I=-22:TP=-1.5:LRA=2]"'';
  };
}
