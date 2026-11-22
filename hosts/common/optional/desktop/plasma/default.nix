{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../common.nix
  ];

  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.packagekit.enable = false;
  environment.plasma6.excludePackages = [pkgs.kdePackages.discover];

  # ksystemstats counts a client's repeated subscribe of one sensor twice but its single
  # unsubscribe once, so the sensor stays subscribed after the client is done. libksysguard
  # subscribes once per Sensor object; two SysPeek widgets probing gpu/gpu0 leave the NVIDIA
  # sensors subscribed, keeping `nvidia-smi dmon` running and the dGPU out of D3cold.
  nixpkgs.overlays = [
    (_: prev: {
      kdePackages = prev.kdePackages.overrideScope (_: kprev: {
        ksystemstats = kprev.ksystemstats.overrideAttrs (old: {
          patches = (old.patches or []) ++ [./patches/ksystemstats-refcount-client-subscriptions.patch];
        });
      });
    })
  ];

  # Installs kdeconnect-kde and opens TCP/UDP 1714-1764 for the protocol.
  programs.kdeconnect.enable = true;

  security.pam.services.sddm.kwallet.enable = true;
  security.pam.services.kde.kwallet.enable = true;
  security.pam.services.login.kwallet.enable = true;

  programs.ssh.startAgent = true;
  programs.ssh.enableAskPassword = true;
  programs.ssh.askPassword = lib.mkForce "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";

  environment.systemPackages = [
    pkgs.kdePackages.ksshaskpass
    pkgs.kdePackages.plasma-keyboard
    pkgs.kdePackages.kio-snapshot
  ];
  environment.sessionVariables.SSH_ASKPASS_REQUIRE = "prefer";
}
