{lib, ...}: let
  models = {
    sol = "openai-codex/gpt-6.2-sol";
    terra = "openai-codex/gpt-6.1-terra";
    astra = "openai-codex/gpt-6.3-astra";
    opus = "anthropic/claude-opus-5-6";
  };
  at = model: level: "${model}:${level}";

  # Roles shared by every preset: cheap side tasks stay on Terra.
  helperRoles = lib.genAttrs ["smol" "tiny" "advisor" "commit" "vision"] (_: at models.terra "medium");

  presets = {
    gpt.modelRoles =
      helperRoles
      // {
        default = at models.sol "medium";
        task = at models.sol "medium";
        slow = at models.sol "high";
        plan = at models.sol "xhigh";
      };
    claude.modelRoles =
      helperRoles
      // {
        default = at models.opus "medium";
        task = at models.opus "medium";
        slow = at models.opus "high";
        plan = at models.opus "high";
      };
  };
  defaultPreset = "gpt";
in {
  nixfiles.omp.settings = {
    enabledModels = builtins.attrValues models;
    modelPresets = presets;
    modelPreset = defaultPreset;
    modelRoleStorage = "session";
    # Fallback after /modelpreset clear; also replaces stale roles in config.yml.
    inherit (presets.${defaultPreset}) modelRoles;
    defaultThinkingLevel = "medium";
    edit.modelVariants.${models.opus} = "replace";
  };
}
