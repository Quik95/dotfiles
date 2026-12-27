# dotfiles

## Layout

The layout follows [Misterio77/nix-config](https://github.com/Misterio77/nix-config):
hosts import shared modules explicitly; nothing is auto-imported.

```
hosts/
  common/global/        NixOS config for every host
  common/optional/      NixOS modules a host opts into (desktop/{plasma,gnome}, networking/, storage/, pipewire, steam, …)
  common/users/<user>/  user accounts
  common/secrets/       system SOPS files shared between hosts
  <host>/default.nix    NixOS entry point of the host
home/<user>/
  global/               Home Manager config for every host
  features/             Home Manager features a host opts into (ai, dev, ide, desktop/plasma, …)
  secrets/              user SOPS files
  <host>.nix            Home Manager entry point of the host
modules/
  nixos/                reusable NixOS modules with options (exported as nixosModules)
  home-manager/         reusable Home Manager modules with options (exported as homeManagerModules)
lib/                    shared helpers and constants (env.nix, wrap-with-secrets.nix)
nix/                    flake helper modules (apps.nix, checks.nix)
```

Home Manager runs standalone (`homeConfigurations`), separately from NixOS.

## Adding a host

Add an entry to `hosts` in `flake.nix`. Set `nixosModule` to
`./hosts/<hostname>` and `homeModule` to `./home/sebastian/<hostname>.nix`.
The flake automatically exposes the NixOS configuration, the
`sebastian@<hostname>` profile, and a Home Manager check (currently for
`x86_64-linux`). `homeModule` is optional; without it the host gets no Home
Manager profile.

### Testing a host in a VM

In the background, as the user unit `nixos-vm-<hostname>`:

```bash
nix run .#vm-start -- vps              # build and start
journalctl --user -u nixos-vm-vps -f   # serial console
nix run .#vm-stop -- vps               # poweroff over SSH; kills QEMU after 60 s
```

In the foreground, with the console in the terminal (`Ctrl+A X` quits):

```bash
nixos-rebuild build-vm --flake .#vps
./result/bin/run-vps-vm
```

The VM keeps its disk in `$XDG_STATE_HOME/nixos-vms/<hostname>.qcow2`
(`~/.local/state/nixos-vms/` by default; `NIX_DISK_IMAGE` overrides it); delete
the file to start from a clean disk. The `vps` VM runs on the serial console and forwards SSH to
`localhost:2222` (`ssh -p 2222 sebastian@localhost`).

`hosts/<hostname>/default.nix` imports the hardware configuration,
`../common/global`, `../common/users/sebastian`, and the
`../common/optional/*` modules the host needs, and sets
`networking.hostName` and `system.stateVersion`.
`home/sebastian/<hostname>.nix` imports `./global` and the `./features/*` the
host needs.

Add new files to Git so the flake can see them.

### Choosing a desktop environment

Each host picks its desktop with two matching imports:

| Desktop | NixOS | Home Manager |
|---|---|---|
| Plasma | `../common/optional/desktop/plasma` | `./features/desktop/plasma` |
| GNOME | `../common/optional/desktop/gnome` | `./features/desktop/gnome` |

The Home Manager feature sets the `desktop` option, which shared features read
(such as `features/desktop/common/default-apps.nix`, `features/flatpak.nix`,
`features/cli/gpg`, `features/multimedia/mpv/scripts.nix`). A host without a desktop
imports neither and leaves `desktop = null`.

After switching, rebuild NixOS and Home Manager, then log out and select the
new session in GDM or SDDM before logging back in.

## Secrets

`.sops.yaml` at the repository root covers `hosts/*/secrets/` and
`home/*/secrets/`:

```bash
sops home/sebastian/secrets/<file>.yaml
sops hosts/common/secrets/<file>.env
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

### 3) Restore the Secure Boot keys from backup

Hosts with `boot.loader.limine.secureBoot.enable` (`sebastian-laptop-legion`)
need the sbctl keys in `/var/lib/sbctl` before activation; without that
directory the bootloader installation fails. Skip this step on other hosts.

```bash
sudo mkdir -p /var/lib/sbctl
sudo cp -rT "<backup-path>/sbctl" /var/lib/sbctl
sudo chown -R root:root /var/lib/sbctl
sudo chmod -R go-rwx /var/lib/sbctl/keys
```

Without a backup, turn Secure Boot off, put the firmware in Setup Mode, then
create and enroll new keys. `-m -f` keeps the Microsoft certificates, which
Windows needs, and the firmware vendor's own:

```bash
sudo nix run nixpkgs#sbctl -- create-keys
sudo nix run nixpkgs#sbctl -- enroll-keys -m -f
```

Turn Secure Boot back on in the firmware after activating the system in step 5.

### 4) Generate `hardware-configuration.nix` for the new host

Create the new host's directory (`new-host` in this example), then generate its
hardware configuration. Do not manually replace an existing host's file.

```bash
sudo nixos-generate-config --show-hardware-config > hosts/new-host/hardware-configuration.nix
```

Make sure `hosts/new-host/default.nix` imports this file.

### 5) Validate and activate

These commands use the existing host `sebastian-laptop-legion`. For a new host,
replace that name with the corresponding entry in `hosts` in `flake.nix`:

```bash
nix flake show --no-write-lock-file
nix build '.#nixosConfigurations.sebastian-laptop-legion.config.system.build.toplevel' --dry-run --quiet
nix build '.#homeConfigurations."sebastian@sebastian-laptop-legion".activationPackage' --dry-run --quiet
sudo nixos-rebuild switch --flake .#sebastian-laptop-legion --quiet
home-manager switch --flake '.#sebastian@sebastian-laptop-legion'
```
