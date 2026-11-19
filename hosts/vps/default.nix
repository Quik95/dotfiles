# Generic KVM VPS: virtio disk, root on the "nixos" label (the layout of
# system.build.images.qemu). Replace with disko or the provider's
# hardware-configuration.nix once a provider is chosen.
{modulesPath, ...}: {
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")

    ../common/global
    ../common/users/sebastian
  ];

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  networking.hostName = "vps";
  networking.useDHCP = true;

  boot.loader.grub.device = "/dev/vda";
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  # No man pages, info or NixOS/Nix manuals on the server.
  documentation.enable = false;
  documentation.man.enable = false;

  # Key-only login and no user password, so sudo cannot prompt.
  security.sudo.wheelNeedsPassword = false;

  # `nixos-rebuild build-vm`: headless console, SSH on localhost:2222.
  virtualisation.vmVariant.virtualisation = {
    graphics = false;
    forwardPorts = [
      {
        from = "host";
        host.port = 2222;
        guest.port = 22;
      }
    ];
  };

  system.stateVersion = "26.11";
}
