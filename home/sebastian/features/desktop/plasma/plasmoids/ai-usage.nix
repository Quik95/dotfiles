{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  settings = {
    providers = {
      claude = true;
      openai = true;
      antigravity = false;
      kiro = false;
      grok = false;
    };
    sessionsEnabled = false;
    pollSec = 60;
    themeAccent = true;
  };

  syncSettings = pkgs.writeShellApplication {
    name = "tidesi-sync-settings";
    runtimeInputs = [pkgs.coreutils pkgs.jq];
    text = ''
      file=${lib.escapeShellArg "${config.xdg.configHome}/tidesi/hyprland-settings.json"}
      umask 077
      mkdir -p "$(dirname "$file")"
      [ -s "$file" ] || echo '{}' > "$file"

      tmp=$(mktemp "$file.XXXXXX")
      trap 'rm -f "$tmp"' EXIT
      jq --slurpfile declared ${pkgs.writeText "tidesi-settings.json" (builtins.toJSON settings)} \
        '. * $declared[0]' "$file" > "$tmp"
      mv -f "$tmp" "$file"
    '';
  };
in {
  home.packages = [inputs.tidesi.packages.${pkgs.stdenv.hostPlatform.system}.default];

  # A running widget overwrites the file with its own copy, so merge before it starts.
  xdg.configFile."systemd/user/plasma-plasmashell.service.d/tidesi-settings.conf".text = ''
    [Service]
    ExecStartPre=-${lib.getExe syncSettings}
  '';
}
