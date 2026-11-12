{inputs, ...}: {
  imports = [inputs.bootvine.nixosModules.default];

  services.bootvine.enable = true;

  # Keep pre-bootvine kernel messages to errors so they don't clutter the screen.
  boot.consoleLogLevel = 3;
}
