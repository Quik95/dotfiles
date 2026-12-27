{
  pkgs,
  lib,
  config,
  sources,
  ...
}: let
  # Not in nixpkgs; AdaCore's release binary needs patching to run on NixOS.
  ada-language-server = pkgs.stdenv.mkDerivation {
    inherit (sources.ada-language-server) pname version src;
    nativeBuildInputs = [pkgs.autoPatchelfHook];
    buildInputs = [pkgs.gmp pkgs.stdenv.cc.cc.lib];
    installPhase = ''
      install -Dm755 vscode/ada/x64/linux/ada_language_server -t $out/bin
    '';
    meta.mainProgram = "ada_language_server";
  };
in {
  nixfiles.lsp.servers = {
    # Zed's Ada extension reads `lsp.als` for both its Ada and GPR servers.
    als = {
      package = ada-language-server;
      command = [(lib.getExe ada-language-server)];
      extensionToLanguage = {
        ".adb" = "ada";
        ".ads" = "ada";
        ".ada" = "ada";
      };
    };
    bashls = {
      package = pkgs.bash-language-server;
      command = [(lib.getExe pkgs.bash-language-server) "start"];
      enableInZed = false;
      extensionToLanguage = {
        ".sh" = "shellscript";
        ".bash" = "shellscript";
        ".zsh" = "shellscript";
        ".ksh" = "shellscript";
      };
    };
    clangd = {
      package = pkgs.clang-tools;
      command = ["${pkgs.clang-tools}/bin/clangd"];
      extensionToLanguage = {
        ".c" = "c";
        ".h" = "c";
        ".cc" = "cpp";
        ".cpp" = "cpp";
        ".cxx" = "cpp";
        ".hh" = "cpp";
        ".hpp" = "cpp";
        ".hxx" = "cpp";
      };
    };
    roslyn = {
      package = pkgs.roslyn-ls;
      command = [
        "${pkgs.roslyn-ls}/bin/Microsoft.CodeAnalysis.LanguageServer"
        "--stdio"
        "--logLevel"
        "Information"
        "--extensionLogDirectory"
        "${config.xdg.stateHome}/lsp/roslyn"
      ];
      extensionToLanguage = {
        ".cs" = "csharp";
        ".csx" = "csharp";
      };
    };
    superhtml = {
      package = pkgs.superhtml;
      command = [(lib.getExe pkgs.superhtml) "lsp"];
      enableInZed = false;
      extensionToLanguage = {
        ".html" = "html";
        ".shtml" = "html";
        ".htm" = "html";
      };
    };
    vscode-json-language-server = {
      package = pkgs.vscode-json-languageserver;
      command = [(lib.getExe pkgs.vscode-json-languageserver) "--stdio"];
      zedName = "json-language-server";
      extensionToLanguage = {
        ".json" = "json";
        ".jsonc" = "jsonc";
      };
    };
    nixd = {
      package = pkgs.nixd;
      command = [(lib.getExe pkgs.nixd)];
      settings.nixd.formatting.command = ["${pkgs.alejandra}/bin/alejandra" "--"];
      extensionToLanguage = {
        ".nix" = "nix";
      };
    };
    basedpyright = {
      package = pkgs.basedpyright;
      command = ["${pkgs.basedpyright}/bin/basedpyright-langserver" "--stdio"];
      extensionToLanguage = {
        ".py" = "python";
        ".pyi" = "python";
      };
    };
    ruff = {
      package = pkgs.ruff;
      command = [(lib.getExe pkgs.ruff) "server"];
      isLinter = true;
      extensionToLanguage = {
        ".py" = "python";
        ".pyi" = "python";
      };
    };
    rust-analyzer = {
      package = pkgs.rust-analyzer;
      command = [(lib.getExe pkgs.rust-analyzer)];
      extensionToLanguage = {
        ".rs" = "rust";
      };
    };
    tinymist = {
      package = pkgs.tinymist;
      command = [(lib.getExe pkgs.tinymist) "lsp"];
      extensionToLanguage = {
        ".typ" = "typst";
        ".typc" = "typst";
      };
    };
    vtsls = {
      package = pkgs.vtsls;
      command = [(lib.getExe pkgs.vtsls) "--stdio"];
      extensionToLanguage = {
        ".ts" = "typescript";
        ".tsx" = "typescriptreact";
        ".js" = "javascript";
        ".jsx" = "javascriptreact";
        ".mjs" = "javascript";
        ".cjs" = "javascript";
        ".mts" = "typescript";
        ".cts" = "typescript";
      };
    };
    zls = {
      package = pkgs.zls;
      command = [(lib.getExe pkgs.zls)];
      extensionToLanguage = {
        ".zig" = "zig";
        ".zon" = "zig";
      };
    };
    terraform-ls = {
      package = pkgs.terraform-ls;
      command = [(lib.getExe pkgs.terraform-ls) "serve"];
      extensionToLanguage = {
        ".tf" = "terraform";
        ".tfvars" = "terraform-vars";
      };
    };
    # Zed's dependency-version helper has no standalone language mapping.
    package-version-server = {
      package = pkgs.package-version-server;
      command = [(lib.getExe pkgs.package-version-server)];
      extensionToLanguage = {};
    };
  };

  # zls needs a zig toolchain on PATH for build-on-save and std resolution.
  home.packages = lib.mapAttrsToList (_: s: s.package) config.nixfiles.lsp.servers ++ [pkgs.zig];
}
