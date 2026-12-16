{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  llmAgentsPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  ccstatuslineSettings = {
    version = 3;
    colorLevel = 3;
    flexMode = "full-minus-40";
    compactThreshold = 60;
    inheritSeparatorColors = false;
    globalBold = false;
    gitCacheTtlSeconds = 5;
    minimalistMode = false;
    lines = [
      [
        {
          id = "1";
          type = "model";
          color = "cyan";
        }
        {
          id = "21";
          type = "custom-text";
          customText = " (";
          color = "cyan";
        }
        {
          id = "20";
          type = "thinking-effort";
          rawValue = true;
          color = "cyan";
        }
        {
          id = "22";
          type = "custom-text";
          customText = ")";
          color = "cyan";
        }
        {
          id = "2";
          type = "separator";
        }
        {
          id = "10";
          type = "context-bar";
        }
        {
          id = "4";
          type = "separator";
        }
        {
          id = "5";
          type = "git-branch";
          color = "magenta";
        }
        {
          id = "6";
          type = "separator";
        }
        {
          id = "7";
          type = "git-changes";
          color = "yellow";
        }
      ]
      [
        {
          id = "11";
          type = "session-usage";
          metadata = {display = "progress";};
        }
        {
          id = "18";
          type = "custom-text";
          customText = " ";
        }
        {
          id = "16";
          type = "reset-timer";
        }
        {
          id = "12";
          type = "separator";
        }
        {
          id = "13";
          type = "weekly-usage";
          metadata = {display = "progress";};
        }
        {
          id = "19";
          type = "custom-text";
          customText = " ";
        }
        {
          id = "17";
          type = "weekly-reset-timer";
        }
        {
          id = "14";
          type = "separator";
        }
        {
          id = "15";
          type = "vim-mode";
        }
      ]
      []
    ];
    powerline = {
      enabled = false;
      separators = [""];
      separatorInvertBackground = [false];
      startCaps = [];
      endCaps = [];
      autoAlign = false;
      continueThemeAcrossLines = false;
    };
  };
  ccstatuslineSettingsFile = pkgs.writeText "ccstatusline-settings.json" (builtins.toJSON ccstatuslineSettings);
  ccstatuslineSettingsPath = "${config.xdg.configHome}/ccstatusline/settings.json";
in {
  # ccstatusline updates its settings file, so keep it outside the Nix store.
  # Each activation replaces it, discarding changes made in the ccstatusline TUI.
  home.activation.installCcstatuslineSettings = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run install -d -m 0755 "$(dirname "${ccstatuslineSettingsPath}")"
    run rm -f "${ccstatuslineSettingsPath}"
    run install -m 0644 "${ccstatuslineSettingsFile}" "${ccstatuslineSettingsPath}"
  '';

  programs.claude-code.settings.statusLine = {
    type = "command";
    command = "${llmAgentsPkgs.ccstatusline}/bin/ccstatusline";
    refreshInterval = 10;
  };
}
