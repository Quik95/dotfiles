{
  pkgs,
  inputs,
  ...
}: {
  home.packages = [inputs.tidesi.packages.${pkgs.stdenv.hostPlatform.system}.default];
}
