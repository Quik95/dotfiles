# Development tooling for workstations; servers don't need it.
{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    nixd
    alejandra
    nurl
    hydra-check
  ];

  nix.settings = {
    extra-substituters = ["https://devenv.cachix.org"];
    extra-trusted-public-keys = [
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
    ];
  };
}
