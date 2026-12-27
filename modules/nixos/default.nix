# Reusable NixOS modules that declare options; exported as `nixosModules`.
{
  lenovo-conservation = import ./lenovo-conservation.nix;
  wireless = import ./wireless.nix;
}
