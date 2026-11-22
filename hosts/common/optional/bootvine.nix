{inputs, ...}: {
  # The flake module expects its own package: it takes the systemd units from
  # the package, and pkgs.bootvine ships only the binary.
  imports = [inputs.bootvine.nixosModules.default];

  services.bootvine.enable = true;

  # Keep pre-bootvine kernel messages to errors so they don't clutter the screen.
  boot.consoleLogLevel = 3;
}
