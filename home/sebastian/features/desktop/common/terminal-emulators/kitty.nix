{
  stylix.targets.kitty.enable = true;

  programs.kitty = {
    enable = true;
    shellIntegration.enableFishIntegration = true;
    settings = {
      copy_on_select = "no";
      disable_ligatures = "never";
      enable_audio_bell = "no";
      paste_actions = "quote-urls-at-prompt";
      scrollback_lines = 1000000;
      # An explicit pager command keeps bat from adding less's -F, which would
      # close scrollback shorter than one screen right away.
      scrollback_pager = ''bat --plain --paging=always --pager "less -R +INPUT_LINE_NUMBER"'';
      strip_trailing_spaces = "smart";
      sync_to_monitor = "yes";
      tab_bar_style = "powerline";
    };
  };
}
