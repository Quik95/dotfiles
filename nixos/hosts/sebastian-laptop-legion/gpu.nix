{
  config,
  lib,
  pkgs,
  ...
}: let
  isGnome = (import ../../../shared/desktop.nix).desktop == "gnome";
  nvidiaBase = config.boot.kernelPackages.nvidiaPackages.latest;
in {
  # RTX 5050 Mobile (Blackwell) + AMD Ryzen 7 hybrid graphics

  services.xserver.videoDrivers = ["nvidia"];

  hardware.graphics.enable = true;

  boot.kernelParams =
    [
      # GPIO 4 on AMDI0030:00 is an ACPI event for the dGPU (`_EVT` case 4:
      # Notify \_SB.PCI0.GPP0.PEGP 0x81). With HDMI driven by the dGPU it fires
      # right after entering s2idle and wakes the system immediately. Keep the
      # runtime interrupt, drop only its wake capability.
      "gpiolib_acpi.ignore_wake=AMDI0030:00@4"
    ]
    # In switchable (hybrid) mode the eDP panel hangs off amdgpu and advertises
    # PSR-SU (DPCD 0x04). Under mutter, amdgpu trips a WARN in
    # mod_power_set_psr_event within seconds and the panel stops updating
    # (cursor included) until a VT switch; seen on 7.2.11 and 7.3.0. KWin never
    # triggered it on 7.2.8/7.2.9. DC_DISABLE_PSR.
    ++ lib.optional isGnome "amdgpu.dcdebugmask=0x10";

  hardware.nvidia = {
    # Required for Blackwell (GB***) and newer architectures
    open = true;

    # Since 615 the open module probes in an `nv-probe` kthread, and on 7.3
    # kthreads start in an empty nullfs root. `filp_open()` on the PCI sysfs
    # `config` file fails, so RM treats runtime PM as unavailable and RTD3 shows
    # "Not supported" (dGPU stays in D0). Patch from CachyOS/kernel-patches;
    # drop once NVIDIA ships it (patch failing to apply = upstreamed).
    package =
      nvidiaBase
      // {
        open = nvidiaBase.open.overrideAttrs (old: {
          patches = (old.patches or []) ++ [./nvidia-open-sysfs-config-init-fs.patch];
        });
      };
    modesetting.enable = true;

    nvidiaSettings = false;

    # Save and restore VRAM across suspend/resume to prevent Xid 13
    # (shader corruption / missing textures after wake).
    powerManagement.enable = true;
    # RTD3: power the dGPU off (D3cold) while idle.
    powerManagement.finegrained = true;

    # Enable NVIDIA Dynamic Boost through nvidia-powerd.
    dynamicBoost.enable = true;

    nvidiaPersistenced = false;

    # PRIME offload: AMD iGPU composites, dGPU renders on demand
    # (`nvidia-offload <cmd>`). HDMI on the dGPU works via display offload.
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;

      # AMD iGPU: 65:00.0 (0x65 = 101 decimal)
      amdgpuBusId = "PCI:101:0:0";
      # NVIDIA: 01:00.0
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # In Discrete Graphics mode with only the external monitor on, the driver
  # drops to P5 with VRAM at 810 MHz (9001 MHz with eDP on as well). Composite
  # GPU time then alternates between ~2 and ~6 ms, peaking at 13 ms; KWin's render
  # time estimate (mean + 2x peak-held variance) crosses the 16.7 ms refresh
  # interval and switches to triple buffering, which falls into 30 Hz. With VRAM
  # locked: max 6 ms, no drops, no measurable idle power difference (11-12 W).
  # Skipped in hybrid mode (eDP on amdgpu), where the dGPU should reach D3cold.
  # See docs/plasma-hdmi-nvidia-frame-pacing.md.
  # Started when nvidia-drm registers its card (module load time varies) and again
  # after resume. Connectors appear right after the card, hence the short wait.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNEL!="card*-*", ACTION=="add", DRIVERS=="nvidia", TAG+="systemd", ENV{SYSTEMD_WANTS}+="nvidia-lock-memory-clock.service"
  '';
  systemd.services.nvidia-lock-memory-clock = {
    description = "Lock NVIDIA VRAM clock in Discrete Graphics mode";
    wantedBy = ["suspend.target"];
    after = ["suspend.target"];
    serviceConfig = {
      Type = "oneshot";
      ExecCondition = pkgs.writeShellScript "nvidia-drives-edp" ''
        shopt -s nullglob
        for ((i = 0; i < 50; i++)); do
          edp=(/sys/bus/pci/devices/0000:01:00.0/drm/card*/card*-eDP-*)
          ((''${#edp[@]})) && exit 0
          ${pkgs.coreutils}/bin/sleep 0.1
        done
        exit 1
      '';
      ExecStart = "${lib.getBin config.hardware.nvidia.package}/bin/nvidia-smi --lock-memory-clocks=9001,9001";
    };
  };
}
