{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.nixfiles.omp;
  yaml = pkgs.formats.yaml {};
  ompPackage = pkgs.omp;
  # Install at launch rather than activation: PI_CODING_AGENT_DIR is a runtime choice.
  ompInstallRules = pkgs.writeShellScript "omp-install-rules" ''
    set -euo pipefail
    rules_dir="''${PI_CODING_AGENT_DIR:-$HOME/.omp/agent}/rules"
    ${pkgs.coreutils}/bin/mkdir -p -- "$rules_dir"
    ${pkgs.coreutils}/bin/install -m 0644 -- ${./rules}/*.md "$rules_dir/"
  '';
  ompWrapped = pkgs.symlinkJoin {
    name = "${ompPackage.pname}-with-home-manager-config";
    paths = [ompPackage];
    nativeBuildInputs = [
      pkgs.makeWrapper
      pkgs.installShellFiles
    ];
    postBuild = ''
      wrapProgram "$out/bin/omp" \
        ${lib.escapeShellArgs cfg.wrapperArgs} \
        --run '${ompInstallRules} || exit $?'

      ${lib.optionalString (pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform) ''
        HOME=$TMPDIR $out/bin/omp completions fish > omp.fish
        HOME=$TMPDIR $out/bin/omp completions bash > omp.bash
        HOME=$TMPDIR $out/bin/omp completions zsh > _omp
        installShellCompletion --cmd omp \
          --bash --name omp omp.bash \
          --fish --name omp.fish omp.fish \
          --zsh --name _omp _omp
      ''}
    '';
  };
in {
  imports = [
    inputs.omp.homeManagerModules.default

    ./browser.nix
    ./integrations.nix
    ./models.nix
  ];

  options.nixfiles.omp = {
    settings = lib.mkOption {
      inherit (yaml) type;
      default = {};
      description = "Settings merged into the writable ~/.omp/agent/config.yml on activation.";
    };
    wrapperArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Extra makeWrapper arguments for the omp binary.";
    };
  };

  config = {
    programs.omp = {
      enable = true;
      package = ompWrapped;
      # The upstream module overwrites config.yml on every switch; merge instead below.
      settings = null;
    };

    # Declared keys win on each switch; keys set at runtime (/settings, onboarding,
    # /modelpreset save) survive, like programs.claude-code.mutableSettings.
    home.activation.ompSettings = lib.hm.dag.entryAfter ["linkGeneration"] (
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "yaml";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.home.homeDirectory}/.omp/agent/config.yml";
        staticSettings = yaml.generate "omp-config.yml" cfg.settings;
        mode = "600";
      }
    );

    nixfiles.omp.settings = {
      memory.backend = "mnemopi";
      astGrep.enabled = true;
      python.interpreter = lib.getExe pkgs.python3;
      composer.tokenRate = true;
      display = {
        cacheMissMarker = true;
        showTurnTime = true;
      };
      advisor.enabled = false;
      hideThinkingBlock = false;
      startup.quiet = true;
      statusLine = {
        compactThinkingLevel = false;
        transparent = true;
        preset = "custom";
        leftSegments = ["vim" "model" "mode" "path" "git" "pr"];
        rightSegments = ["session_name" "token_total" "cache" "context_pct"];
      };
      theme.dark = "titanium";
      terminal.showProgress = true;
      tui = {
        mouse = false;
        vimMode = true;
      };
      update.auto = false;
    };

    home.file.".omp/agent/AGENTS.md".text = config.nixfiles.ai.instructions;
  };
}
