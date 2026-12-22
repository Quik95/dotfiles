# Secrets and SOPS

Reference for managing encrypted secrets, loading runtime values in NixOS and Home Manager, and running root commands with the SOPS sudo secret.

## Encrypted storage and keys

[.sops.yaml](../.sops.yaml) defines encryption rules covering `hosts/<host|common>/secrets/` and `home/<user>/secrets/`. Edit encrypted files with the `sops` CLI:

```bash
sops home/sebastian/secrets/<file>.yaml
sops hosts/common/secrets/<file>.env
```

NixOS and Home Manager use separate age keys:

- **NixOS system secrets:** `/var/lib/sops-nix/key.txt` ([hosts/common/global/sops.nix](../hosts/common/global/sops.nix)).
- **Home Manager and `sops` CLI:** `~/.config/sops/age/keys.txt` ([home/sebastian/global/sops.nix](../home/sebastian/global/sops.nix)).

## Runtime secret patterns

Pass secret file paths (`config.sops.secrets.<name>.path`) and read values at runtime. Never inline secret values in Nix code, never read secret files with `builtins.readFile`, and never place secret values in `home.sessionVariables` or `environment.variables`.

### Secret file at a target path

```nix
sops.secrets.secret-name = {
  sopsFile = ../secrets/secret-name.yaml;
  path = "${config.home.homeDirectory}/.config/app/config";
};
```

### Passing secrets as environment variables

Declare the secret key in the owning Home Manager or NixOS module:

```nix
sops.secrets."API_KEY" = {
  sopsFile = ../secrets/env-secrets.yaml;
  key = "API_KEY";
  format = "yaml";
};
```

For CLI binaries in Home Manager, wrap the binary with `wrapWithSecrets` ([lib/wrap-with-secrets.nix](../lib/wrap-with-secrets.nix), passed via `extraSpecialArgs`):

```nix
toolWrapped = wrapWithSecrets {
  pkg = pkgs.some-cli;
  binary = "some-cli";
  vars = {
    API_KEY = config.sops.secrets."API_KEY".path;
  };
};
```

For systemd services, load the decrypted SOPS file via `EnvironmentFile`:

```nix
systemd.services.some-service.serviceConfig.EnvironmentFile =
  config.sops.secrets.some-service-env.path;
```

## Sudo access for AI agents

The sudo password is encrypted in `home/sebastian/secrets/sudo-password.yaml` and decrypted by Home Manager ([home/sebastian/global/sops.nix](../home/sebastian/global/sops.nix)) to `~/.config/sops-nix/secrets/sudo-password` (mode `0600`).

```bash
sudo -S -p "" -- <command> < "$HOME/.config/sops-nix/secrets/sudo-password"
```

- Never print or expose the password in tool output, prompts, logs, command arguments, or environment variables.
- Sudo access does not authorize destructive or unrelated actions.
- After rotating the account password, update `home/sebastian/secrets/sudo-password.yaml` with `sops` and reactivate Home Manager.
