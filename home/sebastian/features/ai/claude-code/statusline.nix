{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  ccstatusline = pkgs.callPackage ./ccstatusline.nix {src = inputs.ccstatusline;};

  # ccstatusline requires a unique id on every widget.
  withIds =
    lib.imap1 (line:
      lib.imap1 (column: widget: {id = "${toString line}-${toString column}";} // widget));

  ccstatuslineSettings = {
    version = 4;
    colorLevel = 3;
    inheritSeparatorColors = false;
    globalBold = false;
    gitCacheTtlSeconds = 5;
    blockForecastMode = "trapezoid";
    minimalistMode = false;
    lines = withIds [
      [
        {
          type = "model";
          color = "cyan";
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "thinking-effort";
          color = "cyan";
          rawValue = true;
          metadata = {
            brackets = "()";
            levelColors = "true";
          };
        }
        {
          type = "separator";
        }
        {
          type = "context-bar";
        }
        {
          type = "separator";
        }
        {
          type = "git-branch";
          color = "magenta";
          metadata = {hide = "no-git";};
        }
        {
          type = "separator";
        }
        {
          type = "git-changes";
          color = "yellow";
          metadata = {hide = "no-git,zero";};
        }
      ]
      [
        {
          type = "session-usage";
          metadata = {
            display = "progress-short";
            cursor = "true";
            hide = "no-data,at-limit";
          };
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "block-forecast";
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "block-limit-timer";
          color = "red";
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "reset-timer";
          metadata = {hide = "no-data";};
        }
        {
          type = "separator";
        }
        {
          type = "weekly-usage";
          metadata = {
            display = "progress-short";
            cursor = "true";
            hide = "no-data";
          };
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "weekly-limit-timer";
          color = "red";
        }
        {
          type = "separator";
          character = " ";
        }
        {
          type = "weekly-reset-timer";
          metadata = {hide = "no-data";};
        }
      ]
      [
        {
          type = "cache-timer";
          metadata = {hide = "empty";};
        }
        {
          type = "separator";
        }
        {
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
