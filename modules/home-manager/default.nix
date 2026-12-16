# Reusable Home Manager modules that declare options; exported as `homeManagerModules`.
{
  ai = import ./ai.nix;
  desktop = import ./desktop.nix;
  hardware = import ./hardware.nix;
  lsp = import ./lsp.nix;
}
