{
  self,
  pkgs,
  lib,
  env,
  homeHosts,
}:
lib.mapAttrs' (
  hostname: _:
    lib.nameValuePair "home-manager-${hostname}"
    self.homeConfigurations."${env.username}@${hostname}".activationPackage
)
homeHosts
// {
  formatting = pkgs.runCommand "check-formatting" {} ''
    ${pkgs.alejandra}/bin/alejandra --check --quiet ${self}
    touch "$out"
  '';

  actionlint =
    pkgs.runCommand "check-actionlint" {
      nativeBuildInputs = [pkgs.actionlint pkgs.shellcheck];
    } ''
      actionlint -color ${self}/.github/workflows/*.yml
      touch "$out"
    '';

  zizmor =
    pkgs.runCommand "check-zizmor" {
      nativeBuildInputs = [pkgs.zizmor pkgs.git];
    } ''
      # zizmor only reads .github/workflows/actions.lock inside a Git root,
      # and the flake source has no .git, so audit a copy turned into one.
      cp -r ${self}/.github .github
      chmod -R u+w .github
      git init --quiet
      zizmor --offline --persona=regular --no-progress .github/workflows
      touch "$out"
    '';
}
