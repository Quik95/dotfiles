# AGENTS.md — NixOS hosts

Rules and commands specific to `hosts/`. Repo-wide standing orders live in [AGENTS.md](../AGENTS.md).

## Layout and module loading

```
<host>/default.nix      Host entry point (imports hardware-configuration.nix, common/global, common/users/sebastian, and needed common/optional/*)
common/global/          Baseline NixOS config for every host (locale, nix/nh, CLI packages, sops key, PAM, vm-variant) plus all outputs.nixosModules
common/optional/        Opt-in modules grouped by domain (desktop/{common.nix,plasma,gnome}, networking/, storage/) and standalone services (pipewire.nix, steam.nix, laptop-power.nix, …)
common/users/sebastian/ User account definition
common/secrets/         System SOPS files shared across hosts (host-only secrets live in <host>/secrets/)
```

Register each host in `hosts` in [flake.nix](../flake.nix). `homeModule` is optional: headless hosts such as [vps/default.nix](vps/default.nix) omit it and get no Home Manager profile or Home Manager flake check ([README.md](../README.md#adding-a-host)).

## Commands

```bash
nix build '.#nixosConfigurations.<host>.config.system.build.toplevel' --dry-run --quiet          # evaluate NixOS build
nix build '.#nixosConfigurations.<host>.config.system.build.toplevel' --no-link --print-out-paths --quiet  # full build without ./result
nh os build . -H <host>                                                                          # build without activating
nh os switch . -H <host>                                                                         # build and activate
sudo nixos-rebuild test --flake .#<host> --quiet                                                 # temporary activation
sudo nixos-rebuild switch --flake .#<host> --quiet                                               # persistent activation
nix run .#vm-start -- <host> && nix run .#vm-stop -- <host>                                      # run or stop host VM user unit
```

VM disk storage, serial console, and SSH forwarding behavior live in [common/global/vm-variant.nix](common/global/vm-variant.nix), [nix/apps.nix](../nix/apps.nix), and [README.md](../README.md#testing-a-host-in-a-vm).

## Conventions

- **Keep `common/global/` to baseline config every host needs.** Put workstation- or hardware-specific services in `common/optional/` or `<host>/`, and group related optional modules under domain directories (`desktop/`, `networking/`, `storage/`).
- **Keep host-specific overrides in `<host>/`.** Place MAC addresses, interface names, mount options, hardware tweaks, and host-only packages in `<host>/` rather than branching on `networking.hostName` in shared modules.
- **Declare reusable NixOS options in [modules/nixos](../modules/nixos/default.nix).** Place option-declaring modules under `nixfiles.*` and export them in [modules/nixos/default.nix](../modules/nixos/default.nix); [common/global/default.nix](common/global/default.nix) imports every `outputs.nixosModules` entry automatically.
- **Pair desktop modules with Home Manager.** Import `common/optional/desktop/{plasma,gnome}` alongside the matching Home Manager desktop tree ([README.md](../README.md#choosing-a-desktop-environment)). Shared NixOS modules check `config.services.desktopManager.*.enable`.
- **Use `env` for shared values.** NixOS modules receive `inputs`, `outputs`, and `env` ([lib/env.nix](../lib/env.nix)) via `specialArgs`; omit redundant `config = { ... };` wrappers when a module declares no `options`.
- **System secrets use the root age key.** [common/global/sops.nix](common/global/sops.nix) configures `/var/lib/sops-nix/key.txt`; follow [.agents/secrets.md](../.agents/secrets.md) for SOPS file rules and `EnvironmentFile` usage.
