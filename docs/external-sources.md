# External package sources and updates

Reference for sourcing software outside `nixpkgs` and updating `flake.lock` and `_sources/`.

## Packaging order

Before packaging an upstream application from source, check for an existing package in `nixpkgs` and then for a usable prebuilt binary release. On NixOS, patch or wrap prebuilt binaries to resolve their runtime dependencies.

## Where to pin external sources

Pin external sources in [flake.nix](../flake.nix) or [nvfetcher.toml](../nvfetcher.toml) instead of using `fetchurl` in modules:

- **Flake inputs ([flake.nix](../flake.nix)):** use for Nix flakes and branch-tracked non-flake sources (`flake = false`, including binary release assets). Pass inputs through `specialArgs` or `extraSpecialArgs`.
- **`nvfetcher` ([nvfetcher.toml](../nvfetcher.toml)):** use for upstream release- or version-tracked non-flake sources that `nix flake update` cannot bump, only when the upstream repository is not itself a flake whose outputs are consumed. Home Manager modules consume these via the `sources` special arg (`sources.<name>.{src,version}` from `_sources/generated.nix`). Never hand-edit `_sources/`.

## Pinned `nvfetcher` sources

Sources marked `pinned = true` in [nvfetcher.toml](../nvfetcher.toml) are never bumped automatically. `nix run .#update` checks upstream and prints when a newer version is available so the release can be reviewed before bumping with `nix run .#update -- <name>` ([nix/apps.nix](../nix/apps.nix)).

## Update commands

```bash
nix run .#update                                               # update flake inputs and unpinned nvfetcher sources, reformat _sources/, report pinned ones
nix run .#update -- <name>                                     # bump a pinned nvfetcher source after reviewing the upstream release
nix flake update                                               # update all flake inputs only
nix flake update <input-name>                                  # update one flake input
nh os build . -H <host> -U <input-name>                        # update one flake input and build NixOS in one step
nix run nixpkgs#nvfetcher && nix fmt .                         # regenerate all unpinned nvfetcher sources and format _sources/
nix run nixpkgs#nvfetcher -- --filter '^<name>$' && nix fmt .  # regenerate one unpinned nvfetcher source and format _sources/
```

Commit `flake.lock` and `_sources/` after input or source updates.
