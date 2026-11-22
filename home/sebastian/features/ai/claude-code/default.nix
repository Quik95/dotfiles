{
  pkgs,
  lib,
  config,
  wrapWithSecrets,
  aiAgentsSystemInstruction,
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

  home.sessionVariables.CLAUDE_CONFIG_DIR = claudeConfigDir;

  programs.claude-code = {
    enable = true;
    package = claudeWrapped;
    configDir = claudeConfigDir;
    mutableSettings = true;
    enableMcpIntegration = true;
    context = aiAgentsSystemInstruction;
    lspServers =
      lib.mapAttrs (_: s: {
        command = builtins.head s.command;
        args = builtins.tail s.command;
        inherit (s) extensionToLanguage;
      })
      (lib.filterAttrs (_: s: s.extensionToLanguage != {}) config.nixfiles.lsp.servers);

    settings = {
      includeCoAuthoredBy = false;
      respondToBashCommands = false;
      model = "claude-opus-5";
      effortLevel = "low";
      modelSettings."claude-opus-5".effortLevel = "low";
      skipDangerousModePermissionPrompt = true;
      env = {
        "CLAUDE_CODE_DISABLE_1M_CONTEXT" = 1;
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
        additionalDirectories = ["/nix/store"];
        allow = [
          "Read(//nix/store)"
          "Read(//nix/store/**)"
          "LS(//nix/store)"
          "LS(//nix/store/**)"
          "Grep(//nix/store/**)"
        ];
        deny = [
          "Edit(//nix/store/**)"
        ];
      };
      sandbox.filesystem.denyWrite = ["/nix/store"];
    };
  };
}
