{
  lib,
  pkgs,
  ...
}: let
  ompSettingsOverlay = (pkgs.formats.yaml {}).generate "omp-home-manager.yml" {
    memory.backend = "mnemopi";
    astGrep.enabled = true;
    browser = {
      headless = false;
      freezeOnTurnEnd = false;
      idleCloseSec = 0;
    };
    skills.ignoredSkills = ["semble"];
    python.interpreter = lib.getExe pkgs.python3;
    composer.tokenRate = true;
    display = {
      cacheMissMarker = true;
      showTurnTime = true;
    };
    defaultThinkingLevel = "medium";
    advisor.enabled = false;
    enabledModels = [
      "openai-codex/gpt-6.2-astra"
      "openai-codex/gpt-6.2-sol"
      "openai-codex/gpt-6.1-terra"
      "anthropic/claude-opus-5-5"
    ];
    edit.modelVariants."anthropic/claude-opus-5-5" = "replace";
    hideThinkingBlock = false;
    modelRoles = {
      advisor = "openai-codex/gpt-6.1-terra:medium";
      commit = "openai-codex/gpt-6.1-terra:medium";
      default = "openai-codex/gpt-6.2-sol:medium";
      slow = "openai-codex/gpt-6.2-sol:high";
      plan = "openai-codex/gpt-6.2-sol:xhigh";
    };
    startup.quiet = true;
    statusLine = {
      compactThinkingLevel = false;
      transparent = true;
      preset = "custom";
      leftSegments = ["vim" "model" "mode" "path" "git" "pr"];
      rightSegments = ["session_name" "token_total" "cache" "context_pct"];
    };
    theme.dark = "titanium";
    terminal.showProgress = true;
    tui = {
      mouse = false;
      vimMode = true;
    };
    update.auto = false;
  };
in {
  xdg.configFile."omp/home-manager.yml".source = ompSettingsOverlay;

  home.file.".omp/agent/models.yml".source = (pkgs.formats.yaml {}).generate "omp-models.yml" {
    providers.anthropic.modelOverrides.claude-opus-5-5 = {
      contextWindow = 350000;
      maxContextWindow = 1000000;
    };
  };
}
