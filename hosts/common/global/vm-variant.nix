{config, ...}: {
  # `nixos-rebuild build-vm` keeps the VM disk in $XDG_STATE_HOME/nixos-vms/<host>.qcow2
  # instead of ./<host>.qcow2. The value is expanded by the run script, which does
  # not create parent directories itself. NIX_DISK_IMAGE still overrides it.
  virtualisation.vmVariant.virtualisation.diskImage = ''$(dir="''${XDG_STATE_HOME:-$HOME/.local/state}/nixos-vms"; mkdir -p "$dir" && echo "$dir/${config.networking.hostName}.qcow2")'';
}
