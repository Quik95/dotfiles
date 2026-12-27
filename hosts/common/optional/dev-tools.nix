# Development tooling for workstations; servers don't need it.
{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    nixd
    alejandra
    nurl
    hydra-check
  ];

  # devenv, and llm-agents/numtide builds (codex etc.)
  nix.settings = {
    extra-substituters = [
      "https://devenv.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };
}
