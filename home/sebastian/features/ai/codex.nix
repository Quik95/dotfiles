{
  pkgs,
  config,
  wrapWithSecrets,
  ...
}: let
  codexWrapped = wrapWithSecrets {
    pkg = pkgs.codex;
    binary = "codex";
    vars = {
      CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
    };
  };
in {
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
      # Codex does not expand `${VAR}` in headers, so replace the shared entry.
      mcp_servers.context7 = {
        inherit (config.programs.mcp.servers.context7) url;
        bearer_token_env_var = "CONTEXT7_API_KEY";
      };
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
