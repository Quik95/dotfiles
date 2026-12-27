{
  config,
  pkgs,
  lib,
  wrapWithSecrets,
  ...
}: let
  # Zed does not expand variables in the headers of HTTP servers, so run the
  # stdio server, which takes the key from its environment.
  context7 = wrapWithSecrets {
    pkg = pkgs.context7-mcp;
    binary = "context7-mcp";
    vars = {
      CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
    };
  };
in {
  imports = [
    ./keymaps.nix
  ];

  home.packages = with pkgs; [
    eslint
  ];

  programs.zed-editor = {
    enable = true;
    enableMcpIntegration = true;
    extensions = [
      "ada"
      "angular"
      "catppuccin"
      "csharp"
      "git-firefly"
      "html"
      "just"
      "nix"
      "terraform"
      "toml"
      "typst"
      "zig"
    ];
    userSettings = {
      vim_mode = true;
      vim = {
        use_system_clipboard = "never";
        use_smartcase_find = true;
        toggle_relative_line_numbers = false;
        highlight_on_yank_duration = 200;
      };
      # IdeaVim: ignorecase + smartcase, which-key
      use_smartcase_search = true;
      which_key.enabled = true;
      # IntelliJ defaults: sticky lines on, preview tab off
      sticky_scroll.enabled = true;
      preview_tabs.enabled = false;
      buffer_font_size = 14;
      theme = {
        mode = "dark";
        light = "One Light";
        dark = "Catppuccin Macchiato";
      };
      auto_update = false;
      languages = {
        Nix = {
          language_servers = ["nixd"];
          formatter.external = {
            command = lib.getExe pkgs.alejandra;
            arguments = ["--quiet" "-"];
          };
        };
        CSharp = {
          language_servers = ["roslyn"];
        };
        JavaScript = {
          formatter = "prettier";
        };
        Python = {
          language_servers = ["basedpyright" "ruff"];
          formatter = {
            language_server = {
              name = "ruff";
            };
          };
        };
      };
      lsp =
        lib.mapAttrs' (name: server:
          lib.nameValuePair (
            if server.zedName != null
            then server.zedName
            else name
          ) ({
              binary = {
                path = builtins.head server.command;
                arguments = builtins.tail server.command;
              };
            }
            // lib.optionalAttrs (server.settings != null) {
              inherit (server) settings;
            }))
        (lib.filterAttrs (_: server: server.enableInZed) config.nixfiles.lsp.servers);
      completions = {
        lsp_insert_mode = "replace";
      };
      autosave = "on_focus_change";
      format_on_save = "off";
      soft_wrap = "none";
      vertical_scroll_margin = 10;
      relative_line_numbers = "enabled";
      base_keymap = "JetBrains";
      load_direnv = "shell_hook";
      context_servers.context7 = {
        command = "${context7}/bin/context7-mcp";
        args = [];
        env = {};
      };
      command_aliases = {
        "W" = "w";
        "Wq" = "wq";
      };
      indent_guides = {
        enabled = true;
        coloring = "indent_aware";
      };
      agent = {
        enabled = true;
        use_modifier_to_send = true;
        enable_feedback = false;
        single_file_review = false;
        default_model = {
          provider = "copilot_chat";
          model = "gemini-3-flash-preview";
        };
        inline_assistant_model = {
          provider = "copilot_chat";
          model = "gpt-5-mini";
        };
      };
      edit_predictions = {
        provider = "zed";
        mode = "eager";
      };
      inlay_hints = {
        enabled = true;
      };
    };
  };
}
