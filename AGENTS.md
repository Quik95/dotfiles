# AGENTS.md - Repository Guide

This repository manages NixOS hosts and Home Manager profiles via a single flake.

## Scope

- **System configs:** `nixosConfigurations.sebastian-laptop-legion`
- **Home configs:** `homeConfigurations."sebastian@sebastian-laptop-legion"`
- **Platform:** `x86_64-linux` on NixOS unstable
- **Desktop:** chosen per host by importing `hosts/common/optional/desktop/{plasma,gnome}` (NixOS) and `home/sebastian/features/desktop/{plasma,gnome}` (Home Manager, sets the `desktop` option); keep both trees in sync. Shared modules that differ per desktop read `config.desktop` (HM) or `config.services.desktopManager.*.enable` (NixOS), never the hostname
- **Adding hosts:** register NixOS and Home Manager module paths in `hosts` in `flake.nix`; outputs and Home Manager checks are generated automatically. `homeModule` is optional (the `vps` host has none)

## Environment Details

- **Terminal:** Ghostty with Fish shell
- **Editor:** LazyVim (Neovim)
- **Theme:** Stylix (`purple-rain` base24)
- **Age key paths:** NixOS `/var/lib/sops-nix/key.txt`; Home Manager and `sops` CLI `~/.config/sops/age/keys.txt`

## Available Tools

- `comma` is installed system-wide for running packages from `nixpkgs` without adding them permanently. Use `, <command>`, for example `, cowsay neato`.

## Quick Commands

### Validate (safe, non-destructive)

```bash
# Show flake outputs (no lockfile writes)
nix flake show --no-write-lock-file

# Validate flake checks: alejandra formatting, actionlint, zizmor, Home Manager activation
# (CI in .github/workflows/check.yml also dry-runs the NixOS toplevel)
nix flake check . --quiet

# Dry-run Home Manager activation package build
nix build .#homeConfigurations.\"sebastian@sebastian-laptop-legion\".activationPackage --dry-run --quiet

# Dry-run NixOS system build (Legion)
nix build .#nixosConfigurations.sebastian-laptop-legion.config.system.build.toplevel --dry-run --quiet

# Full builds without creating a `./result` symlink
nix build .#homeConfigurations.\"sebastian@sebastian-laptop-legion\".activationPackage --no-link --print-out-paths --quiet
nix build .#nixosConfigurations.sebastian-laptop-legion.config.system.build.toplevel --no-link --print-out-paths --quiet

# Formatting check only
nix fmt . -- --check
```

### Apply configurations

```bash
# NixOS switch (Legion)
sudo nixos-rebuild switch --flake .#sebastian-laptop-legion --quiet

# NixOS test (temporary activation)
sudo nixos-rebuild test --flake .#sebastian-laptop-legion --quiet

# Home Manager switch
home-manager switch --flake .#sebastian@sebastian-laptop-legion

# nh equivalents (`build` builds without activating; result link goes to a temp dir, never pass `-o`/`--out-link`)
nh os build . -H sebastian-laptop-legion
nh os switch . -H sebastian-laptop-legion
nh home build . -c sebastian@sebastian-laptop-legion
nh home switch . -c sebastian@sebastian-laptop-legion
```

### Update inputs

```bash
# Update all flake inputs and nvfetcher sources, then reformat _sources/
nix run .#update

# Update all inputs
nix flake update

# Update one input
nix flake update <input-name>

# Update one input and build in one step
nh os build . -H sebastian-laptop-legion -U <input-name>

# Bump release-pinned sources from nvfetcher.toml (rewrites _sources/), then reformat
nix run nixpkgs#nvfetcher && nix fmt .
```

Sources tracked by upstream release or version rather than branch live in `nvfetcher.toml`, not flake inputs; modules receive them as the `sources` Home Manager special arg (`sources.<name>.{src,version}`). Add a new one there only when it is not itself a flake whose outputs are consumed.

```bash
# Bump one nvfetcher source
nix run nixpkgs#nvfetcher -- --filter '^<name>$' && nix fmt .

# Bump a `pinned = true` source after reviewing the release `nix run .#update` reported
nix run .#update -- <name>
```

Sources marked `pinned = true` in `nvfetcher.toml` are never bumped automatically; `nix run .#update` only prints when a newer version exists so it can be reviewed first.

### Secret management

```bash
# .sops.yaml is at the repo root; rules cover hosts/<dir>/secrets/ and home/<user>/secrets/
sops home/sebastian/secrets/<file>.yaml
sops hosts/common/secrets/<file>.env
```

## Module Loading

Layout follows [Misterio77/nix-config](https://github.com/Misterio77/nix-config); nothing is auto-imported, every host lists its imports explicitly.

- `hosts/<host>/default.nix`: NixOS entry; imports `hardware-configuration.nix`, `../common/global`, `../common/users/sebastian`, and the `../common/optional/*` modules it needs.
- `hosts/common/global/`: NixOS config for every host (locale, nix/nh, CLI packages, sops key, PAM). Also imports every `outputs.nixosModules` entry.
- `hosts/common/optional/`: NixOS modules a host opts into, grouped by domain (`desktop/{common.nix,plasma,gnome}`, `networking/`, `storage/`, plus standalone modules like `pipewire.nix`, `steam.nix`, `laptop-power.nix`, …).
- `hosts/common/secrets/`: system-level SOPS files shared between hosts; host-only secrets go in `hosts/<host>/secrets/`.
- `home/sebastian/<host>.nix`: Home Manager entry; imports `./global` and the `./features/*` it needs.
- `home/sebastian/global/`: HM config for every host (CLI via `features/cli`, sops, stylix, env vars, XDG dirs). Also imports every `outputs.homeManagerModules` entry.
- `home/sebastian/features/`: HM features a host opts into (`ai`, `browsers`, `desktop/{common,plasma,gnome}`, `dev`, `ide`, `multimedia`, …).
- `home/sebastian/secrets/`: user-level SOPS files.
- `lib/`: shared helpers and constants (`env.nix`, `wrap-with-secrets.nix`), passed through `specialArgs`/`extraSpecialArgs`.
- `nix/`: flake helper modules (`apps.nix`, `checks.nix`).
- `modules/{nixos,home-manager}/`: only reusable modules that declare options, exported as `nixosModules` / `homeManagerModules` and listed in their `default.nix`.
- Register a new host in `hosts` in `flake.nix`.

## Code Conventions

- Use 2-space indentation.
- Use double quotes for strings.
- Use kebab-case filenames (example: `laptop-power.nix`).
- System config goes under `hosts/`, Home Manager config under `home/`; a directory module's entry point is `default.nix`.
- Format with `alejandra` via `nix fmt`.

### Module Organization

- **File vs directory:** keep single-file features flat (e.g. `flatpak.nix`, `ssh.nix`). Promote to `<name>/default.nix` once a module has companion scripts, patches (`patches/`), assets, or split sub-modules; import directories without `/default.nix`.
- **Feature ownership:** declare feature-specific `sops.secrets`, `home.sessionVariables`, `stylix.targets.*`, and external flake module `imports` in the owning feature, not in `global/`. Keep `global/` to baseline config needed by every host.
- **Cross-feature boundaries:** share data between features through typed options in `modules/{nixos,home-manager}/` (`nixfiles.*` namespace, alongside top-level `desktop`) rather than cross-feature `_module.args`. Shared developer tooling (LSP servers, `direnv`, `devenv`) belongs in `features/dev/`.
- **Host & hardware isolation:** keep machine-specific overrides (device IDs, interface names, display/disk filters) in `hosts/<host>/` or `home/<user>/<host>.nix`, or gate cross-cutting workarounds behind capability options such as `nixfiles.hardware.nvidia.enable` — never branch on `hostname` in shared features.
- **Splitting & style:** group related optional NixOS modules by domain (`desktop/`, `networking/`, `storage/`), split large modules along functional boundaries (e.g. `keymaps.nix`, `bindings.nix`, `statusline.nix`, `extensions/`), prefer `xdg.{configFile,dataFile}` over `home.file.".config/..."`, and omit redundant `config = { ... };` wrappers when a module declares no `options`.

## External Package Sources

- Prefer pinned `flake.nix` inputs (`flake = false` for non-flake sources, including binary release assets) over `fetchurl` in modules. Pass inputs through `extraSpecialArgs` and commit the resulting `flake.lock` update.
- Before packaging an upstream application from source, check for an existing Nix package and a usable binary release; on NixOS, patch or wrap prebuilt binaries to resolve their runtime dependencies.

## Commit Message Conventions

- Write commit subjects in English.
- Keep the subject concise, single-line, and focused on the change.
- Plain subjects start with a capitalized change verb, such as `Add`, `Enable`, `Fix`, `Update`, `Remove`, `Use`, or `Move`.
- Do not add a trailing period.
- History mixes plain subjects and `type(scope): summary` from `omp commit`; both are accepted.
- With a type prefix, use an area scope matching history (e.g. `ai`, `flake`, `plasma`, `nixos/legion`) and a past-tense lowercase summary.
- Use `fixup!` only for intentional autosquash commits.

## Common Patterns

### Module signature

```nix
{
  pkgs,
  config,
  lib,
  ...
}: {
  # Configuration here
}
```

### Shared environment values

`lib/env.nix` is passed to NixOS and Home Manager modules as the `env` special arg:

```nix
{env, ...}: {
  # Use env.username, env.homeDirectory, env.editor, env.terminal, env.browser, etc.
}
```

### SOPS secret declaration

```nix
sops.secrets.secret-name = {
  sopsFile = ../secrets/secret-name.yaml;
  path = "${config.home.homeDirectory}/.config/app/config";
};
```

### Securely passing secrets as env vars

Use secret file paths (`config.sops.secrets.<name>.path`) and load values at runtime.

```nix
# 1) Define secret (Home Manager or NixOS module)
sops.secrets."API_KEY" = {
  sopsFile = ../secrets/env-secrets.yaml;
  key = "API_KEY";
  format = "yaml";
};

# 2) Wrap binaries and export at runtime (preferred for CLI tools)
#    `wrapWithSecrets` (from lib/wrap-with-secrets.nix) is passed via extraSpecialArgs in HM.
toolWrapped = wrapWithSecrets {
  pkg = pkgs.some-cli;
  binary = "some-cli";
  vars = {
    API_KEY = config.sops.secrets."API_KEY".path;
  };
};

# 3) For services, use environment files from sops paths
systemd.services.some-service.serviceConfig.EnvironmentFile =
  config.sops.secrets.some-service-env.path;
```

Do not put secret values in `home.sessionVariables`/`environment.variables`.
Do not inline secret values in Nix code or use `builtins.readFile` for secret content.

### Sudo access for AI agents

The sudo password is encrypted in `home/sebastian/secrets/sudo-password.yaml`.
Home Manager exposes it at `~/.config/sops-nix/secrets/sudo-password`, a symlink to the decrypted runtime secret with mode `0600`.
Use `sudo -S -p "" -- <command> < "$HOME/.config/sops-nix/secrets/sudo-password"` for commands requiring root.
Never print or expose the password in tool output, prompts, logs, command arguments, or environment variables.
Access does not authorize destructive or unrelated actions. After changing the account password, update the SOPS secret with `sops home/sebastian/secrets/sudo-password.yaml` and reactivate Home Manager.

## Guardrails

1. Never edit `hosts/*/hardware-configuration.nix` manually.
2. Commit `flake.lock` after input updates.
3. Keep secrets encrypted at rest under `hosts/*/secrets/` and `home/*/secrets/`.
4. Do not make NixOS modules import Home Manager modules directly.
5. For Home Manager, do not use backup flags; allow activation conflicts to fail loudly.
6. Pass secrets to programs via SOPS-managed files and runtime loading, not plaintext Nix variables.

## Agent Notes

- Prefer quiet, non-interactive invocations for automation (`--quiet`, `--dry-run` where appropriate).
- `NH_FLAKE` is typically set in shell env vars, but repo-local `.` flake references are preferred in this file.
- Never leave a `result` symlink in the repo: use `nix build --no-link` (add `--print-out-paths` to inspect the output) or `nh ... build`, which links into a temp dir.
- Use `jq` for JSON parsing, not `python3 -m json.tool` or inline Python.
