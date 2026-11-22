{lib, ...}: {
  options.nixfiles.lsp.servers = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        package = lib.mkOption {
          type = lib.types.package;
          description = "Language server package to install.";
        };
        command = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          description = "Command and arguments used to launch the language server.";
        };
        enableInZed = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether to expose this server in Zed's LSP configuration.";
        };
        zedName = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Override the server key name used in Zed (defaults to the attribute name).";
        };
        extensionToLanguage = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = {};
          description = "File extension to language ID mapping for AI coding agents.";
        };
        settings = lib.mkOption {
          type = lib.types.nullOr lib.types.attrs;
          default = null;
          description = "Optional server-specific settings.";
        };
        isLinter = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Whether the server runs as a linter (used by omp).";
        };
      };
    });
    default = {};
    description = "Shared LSP server definitions consumed by editors and AI coding agents.";
  };
}
