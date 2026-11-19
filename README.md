# dotfiles

## Adding a host

Add an entry to `hosts` in `flake.nix`. Set `nixosModule` to
`./nixos/hosts/<hostname>/configuration.nix` and `homeModule` to
`./home-manager/hosts/<hostname>.nix`. Create both files, set
`networking.hostName` to the same hostname, and import the generated hardware
configuration in the NixOS module. The flake automatically exposes the NixOS
configuration, the `sebastian@<hostname>` profile, and a Home Manager check
(currently for `x86_64-linux`).

Keep shared settings in `modules/` and machine-specific overrides in the host
files. Add new files to Git so the flake can see them.

### Choosing a desktop environment

Set the desktop environment in `shared/desktop.nix` to `"plasma"` or `"gnome"`.
Desktop-specific modules use that setting instead of `hostname`. This includes
`modules/wm/plasma/*` and `modules/wm/gnome/*`, along with modules that install
different apps depending on the desktop (`modules/default-apps`,
`modules/flatpak`, `modules/ssh`, `modules/multimedia/mpv.nix`).

After changing the setting, rebuild NixOS and Home Manager, then log out and
select the new session in GDM or SDDM before logging back in.

## Unified modules (nixfiles)

The module layout is based on "Unified Modules":

- `modules/common.nix`: Declares shared options (`nixfiles.*`) and automatically imports `common.nix` and `home.nix` modules.
- `modules/nixos.nix`: The main NixOS module. It automatically imports all `nixos.nix` modules.
- `modules/home-standalone.nix`: Automatically imports `home.nix` modules for `homeConfigurations`, excluding `core/home.nix`.
- `modules/<category>/<module>/common.nix`: Option declarations.
- `modules/<category>/<module>/nixos.nix`: System configuration.
- `modules/<category>/<module>/home.nix`: Optional Home Manager configuration.

Enable the modules in the host's NixOS configuration:

```nix
nixfiles.enable = true;
```

## Setup on a fresh installation

### 1) Clone the repository

```bash
git clone <repo-url> ~/Documents/dotfiles
cd ~/Documents/dotfiles
```

### 2) Restore the SOPS keys from backup

```bash
sudo install -Dm600 "<backup-path>/key.txt" "/var/lib/sops-nix/key.txt"
install -Dm600 "<backup-path>/keys.txt" "$HOME/.config/sops/age/keys.txt"
```

### 3) Generate `hardware-configuration.nix` for the new host

Create the new host's directory (`new-host` in this example), then generate its
hardware configuration. Do not manually replace an existing host's file.

```bash
sudo nixos-generate-config --show-hardware-config > nixos/hosts/new-host/hardware-configuration.nix
```

Make sure `nixos/hosts/new-host/configuration.nix` imports this file.

### 4) Validate and activate

These commands use the existing host `sebastian-laptop-legion`. For a new host,
replace that name with the corresponding entry in `hosts` in `flake.nix`:

```bash
nix flake show --no-write-lock-file
nix build '.#nixosConfigurations.sebastian-laptop-legion.config.system.build.toplevel' --dry-run --quiet
nix build '.#homeConfigurations."sebastian@sebastian-laptop-legion".activationPackage' --dry-run --quiet
sudo nixos-rebuild switch --flake .#sebastian-laptop-legion --quiet
home-manager switch --flake '.#sebastian@sebastian-laptop-legion'
```
