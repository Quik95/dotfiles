{
  hostname,
  config,
  ...
}: let
  inherit (config) desktop;
  aiAgentsBaseInstruction = ''
    Current system: ${hostname} (NixOS unstable, x86_64-linux)
    Desktop environment: ${desktop}

    ## User Edits

    If comments disappear between edits, there is a 95% chance I removed them while reviewing the code. Treat their removal as intentional; do not restore them unless I ask.

    ## Commits

    Never commit unless I explicitly ask in the current conversation. Leave changes uncommitted in the working tree.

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

  # omp uses its built-in Eval browser instead of agent-browser.
  _module.args = {inherit aiAgentsBaseInstruction aiAgentsSystemInstruction;};
  imports = [
    ./claude-code
    ./omp-settings.nix

    ./agy.nix
    ./codex.nix
    ./lsp.nix
    ./mcp.nix
    ./skills
  ];
}
