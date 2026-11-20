{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ./gpu.nix
    ./bluetooth.nix
    ./joystick-overrides.nix
    ./swap.nix

    ../common/global
    ../common/users/sebastian

    ../common/optional/ananicy.nix
    ../common/optional/bootvine.nix
    ../common/optional/btrfs.nix
    ../common/optional/comma.nix
    ../common/optional/desktop.nix
    ../common/optional/dev-tools.nix
    ../common/optional/keyd.nix
    ../common/optional/laptop-power.nix
    ../common/optional/networkmanager.nix
    ../common/optional/pipewire.nix
    ../common/optional/plasma
    ../common/optional/podman.nix
    ../common/optional/snapper.nix
    ../common/optional/steam.nix
    ../common/optional/wifi-manager.nix
    ../common/optional/wireless.nix
  ];

  fileSystems."/".options = ["compress=zstd"];
  fileSystems."/home".options = ["compress=zstd"];

  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    extraEntries = ''
      /CachyOS
        protocol: efi_chainload
        image_path: guid(50dc3c4d-786c-4282-8bc1-3c0bc12ebae7):/EFI/limine/limine_x64.efi

      /Windows
        protocol: efi_chainload
        image_path: guid(37f7fac0-c32a-424d-b7b9-7b9b9581b575):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
    # Drop the top-level current-system entry; boot the newest generation in the submenu by default.
    extraInstallCommands = let
      conf = "${config.boot.loader.efi.efiSysMountPoint}/limine/limine.conf";
    in ''
      ${lib.getExe pkgs.gawk} '
        $0 == "/${config.system.nixos.distroName}" { skip = 1; next }
        skip && /^\/[^\/]/ { skip = 0 }
        skip { next }
        /^default_entry:/ { $0 = "default_entry: 2" }
        { print }
      ' ${conf} > ${conf}.tmp
      ${pkgs.coreutils}/bin/mv ${conf}.tmp ${conf}
    '';
  };
  assertions = [
    {
      assertion = !config.boot.loader.limine.enrollConfig;
      message = "boot.loader.limine.extraInstallCommands rewrites limine.conf after its hash is enrolled.";
    }
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  programs.nh.flake = "${(import ../../shared/env.nix).homeDirectory}/Documents/dotfiles";

  networking.hostName = "sebastian-laptop-legion";
  networking.networkmanager.ethernet.macAddress = "38:a7:46:3b:16:ed";

  hardware.i2c.enable = true;
  nixfiles.power.lenovo-conservation = {
    enable = true;
    mode = 1;
  };

  programs.steam.package = lib.mkDefault (
    pkgs.steam.override {
      extraEnv = {
        MANGOHUD = true;
      };
    }
  );

  boot.kernelParams = [
    "amd_pstate=active"
    # Log the waking IRQ/GPE on every s2idle resume.
    "pm_debug_messages"
  ];

  services.logind.settings.Login.HandleLidSwitch = "suspend";

  # Diagnose spurious s2idle wakes via the EC (GPE 0x03, pm_wakeup_irq=9):
  # log which EC query (_Qxx) fires. Queries are rare (EC transactions are not
  # logged), so this stays cheap on the journal.
  systemd.services.log-ec-queries = {
    description = "Log ACPI EC query numbers for wakeup diagnostics";
    after = ["sys-kernel-debug.mount"];
    requires = ["sys-kernel-debug.mount"];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "log-ec-queries" ''
        echo 'file drivers/acpi/ec.c format Query +p' > /sys/kernel/debug/dynamic_debug/control
      '';
    };
  };

  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowSuspendThenHibernate = "no";
    SuspendState = "mem";
  };

  system.stateVersion = "24.11";
}
