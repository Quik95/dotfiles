{config, ...}: {
  home.sessionVariables.CODEX_HOME = "${config.xdg.configHome}/codex";

  programs.codex = {
    enable = true;
    mutableSettings = true;
    enableMcpIntegration = true;
    settings = {
      model = "gpt-6.1-terra";
      model_reasoning_effort = "medium";
      approval_policy = "never";
      sandbox_mode = "danger-full-access";
      projects = {
        "${config.home.homeDirectory}/Documents/dotfiles".trust_level = "trusted";
      };
      tui = {
        status_line_use_colors = true;
        status_line = [
          "current-dir"
          "git-branch"
          "model-with-reasoning"
          "branch-changes"
          "run-state"
          "context-used"
          "five-hour-limit"
          "weekly-limit"
          "task-progress"
        ];
      };
    };
    context = config.nixfiles.ai.instructions;
  };
}
