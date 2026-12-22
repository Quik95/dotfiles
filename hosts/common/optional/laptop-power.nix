{pkgs, ...}: {
  powerManagement.enable = true;
  services.power-profiles-daemon.enable = true;

  boot.kernelParams = [
    "snd_hda_intel.power_save=1" # Enable power saving for audio
    "nmi_watchdog=0" # NMI watchdog can wake CPU unnecessarily
  ];

  environment.systemPackages = with pkgs; [
    powertop
    acpi
    lm_sensors
  ];
}
