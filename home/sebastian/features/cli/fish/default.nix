{
  pkgs,
  config,
  ...
}: {
  stylix.targets.fish.enable = true;

  home.packages = [
    pkgs.fortune
    pkgs.fzf
    pkgs.grc
  ];

  # env also launches interactive commands; grc would filter their terminal I/O.
  xdg.configFile."fish/conf.d/00-grc-exclusions.fish".text = ''
    contains -- env $grc_plugin_ignore_execs; or set -ga grc_plugin_ignore_execs env
  '';

  programs.fish = {
    enable = true;
    generateCompletions = true;

    shellAbbrs = {
      mkdir = "mkdir -p";
      rm = "rm -I";
      cp = "cp -riv";
      du = "du -sh";
      wl-copy = "wl-copy --trim-newline";
      drsync = "rsync --archive --verbose --progress --partial --info=progress2 --human-readable";
      fP = "fish --private";
      ytt = "yt-dlp --format \'bestvideo[height<=?1080]+bestaudio/best\' -P /tmp/";

      plog = "git log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' --all";
      gs = "git status";
      ga = "git add .";
      gc = "git commit -m";
      gd = "git diff";
    };

    shellAliases = {
      ls = "eza -ahm -F --git --icons --no-permissions --no-user";
      g = "git";
      lg = "lazygit";
      icat = "kitten icat";
      sudo = "run0";
      nix-shell = "nix-shell --run fish";
      wget = "wget --hsts-file=${config.xdg.dataHome}/wget-hsts";
    };

    plugins = with pkgs.fishPlugins; [
      {
        name = "grc";
        src = grc.src;
      }
      {
        name = "autopair";
        src = autopair.src;
      }
      {
        name = "colored-man-pages";
        src = colored-man-pages.src;
      }
      {
        name = "puffer";
        src = puffer.src;
      }
    ];
    functions = {
      fish_greeting = "fortune";
      mkcd = "mkdir -p $argv[1] && cd $argv[1]";
      __enter_or_ls = {
        description = "Run ls when pressing enter on an empty command line";
        body = ''
          set -l buffer (string trim -- (commandline -b))

          if test -z "$buffer"
            commandline -r ls
          end

          commandline -f execute
        '';
      };
      detach = {
        description = "Run command in background and forget about it completely";
        body = builtins.readFile ./detach.fish;
      };
      rgf = {
        description = "Search with ripgrep, pick in fzf, open in nvim";
        body = builtins.readFile ./rg-fzf-nvim.fish;
      };
    };
    interactiveShellInit = ''
      fish_vi_key_bindings

      # Preserve useful default keybindings in insert mode
      bind -M insert \cp up-or-search        # Ctrl+p: previous history
      bind -M insert \cn down-or-search      # Ctrl+n: next history
      bind -M insert \cf forward-char        # Ctrl+f: move forward
      bind -M insert \cb backward-char       # Ctrl+b: move backward
      bind -M insert \ca beginning-of-line   # Ctrl+a: move to beginning
      bind -M insert \ce end-of-line         # Ctrl+e: move to end
      bind -M insert \ck kill-line           # Ctrl+k: delete to end of line
      bind -M insert \cw backward-kill-word  # Ctrl+w: delete word backwards
      bind -M insert ctrl-backspace backward-kill-word # Terminals that report modified keys
      bind -M insert \r __enter_or_ls        # Enter: run ls on an empty command line

      # Auto-escape spaces in existing paths while typing and pasting
      source ${./path-escape.fish}

      # Completion function for detach - suggest commands from PATH
      complete -c detach -a '(__fish_complete_command)'
    '';
  };
}
