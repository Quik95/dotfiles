{
  # Base keymap: JetBrains. Vim-mode bindings mirror ../ideavim/ideavimrc.
  programs.zed-editor.userKeymaps = [
    {
      context = "Editor && vim_mode == insert";
      bindings = {
        # <S-A-Bslash> CallInlineCompletionAction (alt-l accept is a Zed default)
        "alt-|" = "editor::ShowEditPrediction";
      };
    }
    {
      context = "Editor && vim_mode == visual && !menu";
      bindings = {
        "v" = "editor::SelectLargerSyntaxNode";
        "V" = "editor::SelectSmallerSyntaxNode";
      };
    }
    {
      context = "vim_mode == normal || vim_mode == visual";
      bindings = {
        "s" = ["vim::PushSneak" {}];
        "S" = ["vim::PushSneakBackward" {}];
      };
    }
    {
      # Normal mode only: a chord on "=" would delay the visual-mode indent operator.
      context = "VimControl && !menu && vim_mode == normal";
      bindings = {
        "= =" = "editor::Format";
        "- -" = "editor::OrganizeImports";
      };
    }
    {
      context = "VimControl && !menu && vim_mode != operator";
      bindings = {
        "ctrl-u" = ["workspace::SendKeystrokes" "1 5 k z z"];
        "ctrl-d" = ["workspace::SendKeystrokes" "1 5 j z z"];

        "space d d" = ["action::Sequence" ["workspace::ToggleCenteredLayout" "workspace::ToggleAllDocks"]];
        "space d z" = ["action::Sequence" ["workspace::ToggleCenteredLayout" "workspace::ToggleAllDocks" "zed::ToggleFullScreen"]];
        "space d f" = "zed::ToggleFullScreen";

        "tab" = "pane::ActivateNextItem";
        "shift-tab" = "pane::ActivatePreviousItem";
        "space b d" = "pane::CloseActiveItem";
        "space q a" = "pane::CloseAllItems";
        "space q o" = "pane::CloseOtherItems";

        "[ [" = "vim::PreviousMethodStart";
        "] ]" = "vim::NextMethodStart";

        "space h" = "git::FileHistory";

        "g e" = "editor::GoToDiagnostic";
        "g E" = "editor::GoToPreviousDiagnostic";

        "ctrl-a" = "command_palette::Toggle";
        "ctrl-f" = "file_finder::Toggle";
        "ctrl-e" = "file_finder::Toggle";
        "space f u" = "editor::FindAllReferences";
        "space s u" = "editor::FindAllReferences";
        "space s s" = "editor::Hover";
        "space f s" = "outline::Toggle";

        "g i" = "editor::GoToImplementation";
        # IntelliJ GotoDeclaration = definition, or usages when already on it
        # (Zed: go_to_definition_fallback = "find_all_references")
        "g d" = "editor::GoToDefinition";
        # IntelliJ gt = GotoTest (no Zed equivalent)
        "g t" = "editor::GoToTypeDefinition";
        "g b" = "pane::GoBack";
        "g n" = "pane::GoForward";

        "ctrl-x" = "workspace::ToggleAllDocks";

        "space r o" = "editor::ToggleCodeActions";
        "space r e" = "editor::Rename";

        "space e d" = "editor::Hover";
        "space t i" = "editor::Hover";
        "space p i" = "editor::ShowSignatureHelp";

        "enter enter" = "editor::ToggleCodeActions";

        # IdeaVim [w / [b CamelCase humps
        "shift-l" = "vim::NextSubwordStart";
        "shift-h" = "vim::PreviousSubwordStart";
      };
    }
    {
      context = "vim_operator == a || vim_operator == i || vim_operator == cs";
      bindings = {
        "q" = "vim::MiniQuotes";
        "b" = "vim::MiniBrackets";
      };
    }
  ];
}
