{pkgs, ...}: {
  # Power management optimizations for laptop usage
  powerManagement = {
    enable = true;
  };

  # Power profile switching integration for desktop environments (Plasma / GNOME)
  services.power-profiles-daemon.enable = true;

  # Additional kernel parameters for power saving
  boot.kernelParams = [
    # Enable power saving for audio
    "snd_hda_intel.power_save=1"
    # NMI watchdog can wake CPU unnecessarily
    "nmi_watchdog=0"
  ];

  # Install useful power management tools
  environment.systemPackages = with pkgs; [
    powertop
    acpi
    lm_sensors
  ];
}
