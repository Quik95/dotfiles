{
  hostname,
  config,
  ...
}: let
  desktopName =
    if config.desktop != null
    then config.desktop
    else "headless";
  aiAgentsBaseInstruction = ''
    Current system: ${hostname} (NixOS unstable, x86_64-linux)
    Desktop environment: ${desktopName}

    ## User Edits

    If comments disappear between edits, there is a 95% chance I removed them while reviewing the code. Treat their removal as intentional; do not restore them unless I ask.

    ## Commits

    Never commit unless I explicitly ask in the current conversation. Leave changes uncommitted in the working tree.

    ## Code Organization

    - Co-locate companion files (helper scripts, patches, assets, sub-configs) in a dedicated directory with the module that owns them instead of leaving loose files alongside unrelated modules; avoid unnecessary single-file wrapper directories.
    - Keep each feature self-contained: place feature-specific config, env vars, secrets, and integrations with the feature that owns them, and keep global/shared layers minimal.
    - Split oversized or multi-concern files along clear functional boundaries (e.g. core settings vs keybindings, extensions, or layouts), without artificially fragmenting small, cohesive files.
    - Avoid hidden dependencies between sibling features: extract shared capabilities into a common layer or expose an explicit, typed interface/option.
    - Keep host- or environment-specific overrides out of reusable modules; pass them via entry points or explicit capability flags instead of branching on hostnames.

    ## Missing Programs

    If a command is not installed, run it ad hoc from nixpkgs with comma: `, <command> [args...]` (e.g. `, cowsay hi`).

    ## Sudo

    SOPS provides the sudo password in `${config.sops.secrets.sudo-password.path}` (mode `0600`).
    For commands requiring root, pass the file directly to sudo:
    `sudo -S -p "" -- <command> < "${config.sops.secrets.sudo-password.path}"`
    Never print the password, read it into tool output, or include its value in prompts, logs, arguments, or environment variables.
    This access does not authorize destructive or unrelated actions.
  '';
  aiAgentsSystemInstruction = ''
    ${aiAgentsBaseInstruction}
    ## Browser Automation

    Use `agent-browser` for web automation. Run `agent-browser --help` for all commands.

    Core workflow:

    1. `agent-browser open <url>` - Navigate to page
    2. `agent-browser snapshot -i` - Get interactive elements with refs (@e1, @e2)
    3. `agent-browser click @e1` / `fill @e2 "text"` - Interact using refs
    4. Re-snapshot after page changes
  '';
in {
  assertions = [
    {
      assertion = builtins.isString hostname && hostname != "";
      message = "A non-empty hostname is required for AI agent instructions.";
    }
  ];

  # omp reads `base` because it uses its built-in Eval browser instead of agent-browser.
  nixfiles.ai.instructions = {
    base = aiAgentsBaseInstruction;
    system = aiAgentsSystemInstruction;
  };
}
