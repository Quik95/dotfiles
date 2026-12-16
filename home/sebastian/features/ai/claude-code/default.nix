{
  pkgs,
  lib,
  config,
  wrapWithSecrets,
  ...
}: let
  claudeConfigDir = "${config.xdg.configHome}/claude-code";

  claudeWrapped = wrapWithSecrets {
    pkg = pkgs.claude-code;
    binary = "claude";
    vars = {
      CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
    };
  };
in {
  imports = [
    ./statusline.nix
  ];

  programs.claude-code = {
    enable = true;
    package = claudeWrapped;
    configDir = claudeConfigDir;
    mutableSettings = true;
    enableMcpIntegration = true;
    context = config.nixfiles.ai.instructions.system;
    lspServers =
      lib.mapAttrs (_: s: {
        command = builtins.head s.command;
        args = builtins.tail s.command;
        inherit (s) extensionToLanguage;
      })
      (lib.filterAttrs (_: s: s.extensionToLanguage != {}) config.nixfiles.lsp.servers);

    settings = {
      attribution = {
        commit = "";
        pr = "";
      };
      respondToBashCommands = false;
      model = "opus";
      effortLevel = "medium";
      skipDangerousModePermissionPrompt = true;
      includeGitInstructions = false;
      cleanupPeriodDays = 90;
      disableClaudeAiConnectors = true;
      showClearContextOnPlanAccept = true;
      externalEditorContext = true;
      env = {
        CLAUDE_CODE_EXPERIMENTAL_CODE_MODE = "1";
        DISABLE_UPDATES = "1";
      };
      pluginConfigs = {
        "agents-md@builtin" = {
          options = {
            instructionFiles = "claude-md-and-agents-md";
          };
        };
      };
      permissions = {
        defaultMode = "bypassPermissions";
        deny = [
          "Read(/${config.sops.defaultSymlinkPath}/**)"
        ];
      };
    };
  };
}
