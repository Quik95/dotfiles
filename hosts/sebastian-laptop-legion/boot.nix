{
  config,
  lib,
  pkgs,
  ...
}: {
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
  boot.kernelParams = ["amd_pstate=active"];
}
