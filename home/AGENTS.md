# AGENTS.md — Home Manager

Rules and commands specific to `home/`. Repo-wide standing orders live in [AGENTS.md](../AGENTS.md).

## Layout and module loading

```
sebastian/<host>.nix    Host profile entry point (imports ./global and the ./features/* it needs)
sebastian/global/       Baseline HM config for every host (cli, sops, stylix, env-vars, xdg) plus all outputs.homeManagerModules
sebastian/features/     Opt-in features (ai, browsers, cli, desktop/{common,plasma,gnome}, dev, ide, multimedia, flatpak.nix, maestral.nix, mangohud.nix)
sebastian/secrets/      User-level SOPS files
```

Each host with a `homeModule` in `hosts` in [flake.nix](../flake.nix) gets `homeConfigurations."sebastian@<host>"` and a `home-manager-<host>` flake check. Modules receive `inputs`, `outputs`, `hostname`, `env` ([lib/env.nix](../lib/env.nix)), `wrapWithSecrets` ([lib/wrap-with-secrets.nix](../lib/wrap-with-secrets.nix)), and `sources` (`nvfetcher` outputs from [nvfetcher.toml](../nvfetcher.toml)) via `extraSpecialArgs`.

## Commands

```bash
nix build '.#homeConfigurations."sebastian@<host>".activationPackage' --dry-run --quiet          # evaluate HM build
nix build '.#homeConfigurations."sebastian@<host>".activationPackage' --no-link --print-out-paths --quiet  # full build without ./result
nh home build . -c sebastian@<host>                                                              # build without activating
nh home switch . -c sebastian@<host>                                                             # build and activate
home-manager switch --flake '.#sebastian@<host>'                                                 # activate HM profile directly
```

## Module organization

- **Keep features flat until they need companions.** Leave cohesive single-file features flat (`flatpak.nix`, `ssh.nix`). Promote to `<name>/default.nix` once a feature gains scripts, `patches/`, assets, or sub-modules, and import directories without `/default.nix`.
- **Split oversized modules by concern.** Separate distinct areas into focused files such as `keymaps.nix`, `bindings.nix`, `statusline.nix`, or `extensions/`.
- **Keep feature ownership local and `global/` minimal.** Declare feature-specific `sops.secrets`, `home.sessionVariables`, `stylix.targets.*`, and external flake module `imports` in the owning feature, not in `sebastian/global/`. [sebastian/global/stylix.nix](sebastian/global/stylix.nix) sets `stylix.autoEnable = false` (`purple-rain` base24), so each themed feature opts into its own targets. [sebastian/global/default.nix](sebastian/global/default.nix) keeps `plasma-manager` intentionally because non-plasma modules set `programs.plasma.*` under `lib.mkIf`.
- **Share cross-feature state through typed options, not `_module.args`.** Declare reusable options under `nixfiles.*` (alongside top-level `desktop`) in [modules/home-manager](../modules/home-manager/default.nix), imported automatically by [sebastian/global/default.nix](sebastian/global/default.nix). Place shared developer tooling (LSP servers via `nixfiles.lsp.servers`, `direnv`, `devenv`) in [sebastian/features/dev](sebastian/features/dev/default.nix).
- **Prefer locality of behaviour for host and hardware differences.** Host profiles in `sebastian/<host>.nix` declare machine facts as typed `nixfiles.hardware.*` options (`nvidia.enable`, `display.{monitors,layouts}`, from which `display.{width,height,scale,maxCount}` and both desktops' monitor layouts are derived, in [modules/home-manager/hardware.nix](../modules/home-manager/hardware.nix)), and each feature derives its own behaviour from them inside its module, as yt-dlp builds `format` from `nixfiles.hardware.display.height`, instead of host profiles overriding feature settings. Never branch on `hostname`; set feature config directly in a host profile only for opaque device data with no reuse value, such as touchpad device IDs or disk filters.
- **Pair desktop features with NixOS.** `sebastian/features/desktop/{plasma,gnome}` sets `config.desktop` ([modules/home-manager/desktop.nix](../modules/home-manager/desktop.nix)) and must match `hosts/common/optional/desktop/{plasma,gnome}` ([README.md](../README.md#choosing-a-desktop-environment)). Shared features branch on `config.desktop`, never `hostname`.
- **Prefer XDG and minimal wrappers.** Use `xdg.{configFile,dataFile}` instead of `home.file.".config/..."`, and omit redundant `config = { ... };` wrappers when a module declares no `options`.

## Common module pattern

Read shared defaults from `env` ([lib/env.nix](../lib/env.nix)) rather than hardcoding username, home directory, editor, terminal, pager, or browser:

```nix
{
  pkgs,
  config,
  lib,
  env,
  ...
}: {
  # Use env.username, env.homeDirectory, env.editor, env.terminal, env.pager, env.browser
}
```

For user SOPS secrets (`~/.config/sops/age/keys.txt` in [sebastian/global/sops.nix](sebastian/global/sops.nix)) and `wrapWithSecrets`, see [docs/secrets.md](../docs/secrets.md). For `sources.<name>.{src,version}` and pinning external packages, see [docs/external-sources.md](../docs/external-sources.md).
