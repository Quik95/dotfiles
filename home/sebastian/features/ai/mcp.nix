{
  config,
  lib,
  pkgs,
  wrapWithSecrets,
  ...
}: let
  # Codex and Zed do not expand variables in HTTP headers, so every client runs
  # the stdio server, which reads the key itself and keeps it out of their environment.
  context7 = wrapWithSecrets {
    pkg = pkgs.context7-mcp;
    binary = "context7-mcp";
    vars.CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
  };
in {
  sops.secrets."CONTEXT7_API_KEY" = {
    sopsFile = ../../secrets/env-secrets.yaml;
    key = "CONTEXT7_API_KEY";
    format = "yaml";
  };

  programs.mcp = {
    enable = true;
    servers = {
      nixos = {
        command = "nix";
        args = ["run" "github:utensils/mcp-nixos" "--"];
      };
      context7.command = lib.getExe context7;
    };
  };
}
