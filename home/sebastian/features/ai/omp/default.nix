{
  config,
  inputs,
  lib,
  pkgs,
  aiAgentsBaseInstruction,
  ...
}: let
  ompPackage = pkgs.omp;
  # Puppeteer's downloaded Chromium is not patched for NixOS; use nixpkgs Chromium.
  ompBrowserPackage = pkgs.chromium;
  ompBrowserProfile = "${config.xdg.stateHome}/omp-browser/profile";
  # omp exposes no profile setting; the trailing switch wins over omp's own
  # --user-data-dir, so every launch reuses one persistent profile.
  ompBrowser = pkgs.writeShellScript "omp-browser" ''
    ${pkgs.coreutils}/bin/mkdir -p -- ${lib.escapeShellArg ompBrowserProfile}
    exec ${lib.getExe ompBrowserPackage} "$@" --user-data-dir=${lib.escapeShellArg ompBrowserProfile}
  '';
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
        --set PI_CONFIG_FILES "${config.xdg.configHome}/omp/home-manager.yml" \
        --set-default PUPPETEER_EXECUTABLE_PATH "${ompBrowser}" \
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

    ./settings.nix
    ./integrations.nix
    ./presets.nix
  ];

  programs.omp = {
    enable = true;
    package = ompWrapped;
    # OMP owns its mutable global config; Home Manager settings are a
    # read-only overlay, so onboarding and /settings can persist their state.
    settings = null;
  };

  home.file.".omp/agent/AGENTS.md".text = aiAgentsBaseInstruction;
}
