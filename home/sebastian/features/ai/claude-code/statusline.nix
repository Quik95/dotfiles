{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  ccstatusline = pkgs.callPackage ./ccstatusline.nix {src = inputs.ccstatusline;};

  ccstatuslineSettings = {
    version = 4;
    colorLevel = 3;
    inheritSeparatorColors = false;
    globalBold = false;
    gitCacheTtlSeconds = 5;
    blockForecastMode = "trapezoid";
    minimalistMode = false;
    lines = [
      [
        {
          id = "1";
          type = "model";
          color = "cyan";
        }
        {
          id = "2";
          type = "separator";
          character = " ";
        }
        {
          id = "3";
          type = "thinking-effort";
          color = "cyan";
          rawValue = true;
          metadata = {
            brackets = "()";
            levelColors = "true";
          };
        }
        {
          id = "4";
          type = "separator";
        }
        {
          id = "5";
          type = "context-bar";
        }
        {
          id = "6";
          type = "separator";
        }
        {
          id = "7";
          type = "git-branch";
          color = "magenta";
          metadata = {hide = "no-git";};
        }
        {
          id = "8";
          type = "separator";
        }
        {
          id = "9";
          type = "git-changes";
          color = "yellow";
          metadata = {hide = "no-git,zero";};
        }
      ]
      [
        {
          id = "10";
          type = "session-usage";
          metadata = {
            display = "progress-short";
            cursor = "true";
            hide = "no-data,at-limit";
          };
        }
        {
          id = "11";
          type = "separator";
          character = " ";
        }
        {
          id = "12";
          type = "block-forecast";
        }
        {
          id = "13";
          type = "separator";
          character = " ";
        }
        {
          id = "14";
          type = "block-limit-timer";
          color = "red";
        }
        {
          id = "15";
          type = "separator";
          character = " ";
        }
        {
          id = "16";
          type = "reset-timer";
          metadata = {hide = "no-data";};
        }
        {
          id = "17";
          type = "separator";
        }
        {
          id = "18";
          type = "weekly-usage";
          metadata = {
            display = "progress-short";
            cursor = "true";
            hide = "no-data";
          };
        }
        {
          id = "19";
          type = "separator";
          character = " ";
        }
        {
          id = "20";
          type = "weekly-limit-timer";
          color = "red";
        }
        {
          id = "21";
          type = "separator";
          character = " ";
        }
        {
          id = "22";
          type = "weekly-reset-timer";
          metadata = {hide = "no-data";};
        }
      ]
      [
        {
          id = "23";
          type = "cache-timer";
          metadata = {hide = "empty";};
        }
        {
          id = "24";
          type = "separator";
        }
        {
          id = "25";
          type = "last-cache-miss";
        }
      ]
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
    command = "${lib.getExe ccstatusline}";
    refreshInterval = 10;
  };
}
