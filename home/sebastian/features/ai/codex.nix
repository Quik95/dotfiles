{
  pkgs,
  config,
  wrapWithSecrets,
  aiAgentsSystemInstruction,
  ...
}: let
  codexWrapped = wrapWithSecrets {
    pkg = pkgs.codex;
    binary = "codex";
    vars = {
      CODEX_ZAI_API_KEY = config.sops.secrets."CODEX_ZAI_API_KEY".path;
      CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
    };
  };
in {
  sops.secrets."CODEX_ZAI_API_KEY" = {
    sopsFile = ../../secrets/env-secrets.yaml;
    key = "CODEX_ZAI_API_KEY";
    format = "yaml";
  };

  home.sessionVariables.CODEX_HOME = "${config.xdg.configHome}/codex";

  programs.codex = {
    enable = true;
    package = codexWrapped;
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
    context = aiAgentsSystemInstruction;
  };
}
