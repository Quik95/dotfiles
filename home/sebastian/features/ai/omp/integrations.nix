{
  config,
  lib,
  pkgs,
  ...
}: let
  ompMcpServers =
    lib.mapAttrs (
      _: server:
        if server.url != null
        then {
          type = "http";
          inherit (server) url headers;
        }
        else {
          inherit (server) command args env;
        }
    )
    (removeAttrs config.programs.mcp.servers ["agent-browser"]);

  ompMcpConfig = (pkgs.formats.json {}).generate "omp-mcp.json" {
    mcpServers =
      ompMcpServers
      // {
        context7 =
          ompMcpServers.context7
          // {
            headers.Authorization = "!printf 'Bearer %s' \"$(cat ${lib.escapeShellArg config.sops.secrets."CONTEXT7_API_KEY".path})\"";
          };
      };
  };
in {
  home.file.".omp/agent/mcp.json".source = ompMcpConfig;

  home.file.".omp/agent/lsp.json".source = (pkgs.formats.json {}).generate "omp-lsp.json" {
    servers =
      lib.mapAttrs (_: server:
        {
          command = builtins.head server.command;
          args = builtins.tail server.command;
          fileTypes = builtins.attrNames server.extensionToLanguage;
          rootMarkers = ["."];
        }
        // lib.optionalAttrs (server.settings != null) {
          inherit (server) settings;
        }
        // lib.optionalAttrs server.isLinter {
          isLinter = true;
        })
      (lib.filterAttrs (_: server: server.extensionToLanguage != {}) config.nixfiles.lsp.servers)
      // {
        typescript-language-server.disabled = true;
        typescript-native.disabled = true;
        vscode-html-language-server.disabled = true;
        omnisharp.disabled = true;
      };
  };
}
