# Config shared by every host.
{
  inputs,
  outputs,
  ...
}: let
  env = import ../../../shared/env.nix;
in {
  imports =
    [
      inputs.sops-nix.nixosModules.sops
      inputs.nix-index-database.nixosModules.default

      ./locale.nix
      ./nix.nix
      ./packages.nix
      ./pam.nix
      ./sops.nix
      ./vm-variant.nix
    ]
    ++ builtins.attrValues outputs.nixosModules;

  environment.variables = {
    EDITOR = env.editor;
    VISUAL = env.visual;
    TERMINAL = env.terminal;
    PAGER = env.pager;
  };

  nixpkgs.config.allowUnfree = true;
}
