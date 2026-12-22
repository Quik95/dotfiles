# AGENTS.md

NixOS hosts and standalone Home Manager profiles (`x86_64-linux`, NixOS unstable) managed by [flake.nix](flake.nix). Host-addition, VM-testing, desktop-switching, and fresh-install procedures live in [README.md](README.md).

## Context loading

Read the matching guide before editing its area:

| Task or area | Guide |
|---|---|
| NixOS hosts, system modules, VM builds | [hosts/AGENTS.md](hosts/AGENTS.md) |
| Home Manager profiles, features, Stylix, HM modules | [home/AGENTS.md](home/AGENTS.md) |
| Secrets, SOPS files, `wrapWithSecrets`, `EnvironmentFile`, sudo rotation | [docs/secrets.md](docs/secrets.md) |
| External packages, flake inputs, `nvfetcher.toml`, lockfile updates | [docs/external-sources.md](docs/external-sources.md) |
| Adding hosts, switching desktops, fresh installation | [README.md](README.md) |

## Repository layout

```
hosts/        NixOS hosts and system modules (hosts/AGENTS.md)
home/         Standalone Home Manager profiles and features (home/AGENTS.md)
modules/      Option-declaring modules exported as nixosModules and homeManagerModules (modules/nixos/default.nix, modules/home-manager/default.nix)
lib/          Shared constants and helpers passed via specialArgs/extraSpecialArgs (lib/env.nix, lib/wrap-with-secrets.nix)
nix/          Flake checks and apps (nix/checks.nix, nix/apps.nix)
_sources/     nvfetcher-generated source locks (regenerated from nvfetcher.toml; do not hand-edit)
docs/      JIT agent guides (docs/secrets.md, docs/external-sources.md)
```

## Commands

```bash
nix flake show --no-write-lock-file                                # inspect outputs without touching flake.lock
nix flake check . --quiet                                          # run formatting, actionlint, zizmor, and HM checks
nix fmt .                                                          # format Nix files with alejandra (-- --check to verify)
nh os build . -H <host> && nh home build . -c sebastian@<host>     # build NixOS and HM (switch replaces build to activate)
nix run .#update                                                   # update flake inputs and unpinned nvfetcher sources
nix run .#vm-start -- <host> && nix run .#vm-stop -- <host>        # start or stop a host VM user unit
```

Check and app definitions live in [nix/checks.nix](nix/checks.nix), [nix/apps.nix](nix/apps.nix), and [.github/workflows/check.yml](.github/workflows/check.yml). Direct `nix build`, `nixos-rebuild`, `home-manager`, and single-input update commands live in [hosts/AGENTS.md](hosts/AGENTS.md), [home/AGENTS.md](home/AGENTS.md), and [.agents/external-sources.md](.agents/external-sources.md).

- **Never leave a `./result` symlink.** Use `nix build --no-link` (add `--print-out-paths` to inspect outputs) or `nh ... build`, and never pass `-o` or `--out-link` to `nh`.
- **Fail loud on Home Manager conflicts.** Never pass backup flags to `home-manager` or `nh home`.
- **Match CI checks when changing workflows or Legion config.** [.github/workflows/check.yml](.github/workflows/check.yml) runs `nix flake check`, dry-runs `sebastian-laptop-legion`, and runs `gh actions-lock --verify`; keep [.github/workflows/actions.lock](.github/workflows/actions.lock) updated when editing `.github/workflows/*.yml`.
- **Command defaults.** Prefer repo-local `.` flake refs over `NH_FLAKE`, pass `--quiet` and `--dry-run` where appropriate, add new files to Git so flake evaluation sees them, parse JSON with `jq` instead of Python, and run uninstalled tools via `comma` as `, <command>` ([hosts/common/optional/comma.nix](hosts/common/optional/comma.nix)).

## Standing rules

- **Keep NixOS and Home Manager separate.** Never import Home Manager modules from NixOS modules.
- **Never edit `hosts/*/hardware-configuration.nix` manually.** Regenerate hardware configs on the target host ([README.md](README.md#setup-on-a-fresh-installation)).
- **Pair desktop trees.** Keep `hosts/common/optional/desktop/{plasma,gnome}` and `home/sebastian/features/desktop/{plasma,gnome}` in sync.
- **Never branch on hostname in reusable modules.** Keep host- and environment-specific values in host entry points (`hosts/<host>/`, `home/sebastian/<host>.nix`) and pass them to shared modules through explicit, typed capability options declared in `modules/`; subtree specifics live in [hosts/AGENTS.md](hosts/AGENTS.md) and [home/AGENTS.md](home/AGENTS.md).
- **Keep secrets encrypted at rest and load them at runtime only.** Store SOPS files under `hosts/<host|common>/secrets/` or `home/<user>/secrets/`, never inline secrets in Nix or read them with `builtins.readFile`, and follow [.agents/secrets.md](.agents/secrets.md).
- **Run root commands with the SOPS sudo secret.** Invoke root commands as `sudo -S -p "" -- <command> < "$HOME/.config/sops-nix/secrets/sudo-password"`; never print or expose the password, and do not treat access as authorization for destructive or unrelated actions ([.agents/secrets.md](.agents/secrets.md#sudo-access-for-ai-agents)).
- **Nix formatting and style.** Use 2-space indentation, double quotes, kebab-case filenames, `default.nix` for directory module entry points, and `nix fmt` (`alejandra`).
- **Commit messages.** Write an English subject in the imperative mood, starting with a capitalized verb (`Add`, `Fix`, `Update`, `Remove`, `Move`, `Split`), without a `type(scope):` prefix or trailing period, and join related changes with commas and `and`. When the commit spans several changes, add a blank line and a body of `- ` bullets, one imperative change per bullet, wrapped at 72 columns with a two-space continuation indent. Reserve `fixup!` for intentional autosquash commits.
- **System updates.** When a commit bumps `nixpkgs` or all flake inputs (`nix run .#update`, `nix flake update`) instead of one targeted input, title it `Update the system`. Optionally list notable updates (inputs, package versions, nvfetcher sources) and accompanying fixes, such as dropping upstreamed patches, as body bullets.

## Editing these instructions

Keep root `AGENTS.md` to standing orders needed in every session plus JIT links; place subtree-only rules in subtree `AGENTS.md` files and cross-cutting worked references in `docs/`. Keep one home per fact, write current-state prose with one physical line per paragraph, reserve emphasis for clauses that change behavior, and use relative Markdown links without line numbers.
