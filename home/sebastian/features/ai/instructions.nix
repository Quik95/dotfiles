{
  hostname,
  config,
  pkgs,
  ...
}: let
  desktopName =
    if config.desktop != null
    then config.desktop
    else "headless";
  aiAgentsInstruction = ''
    Current system: ${hostname} (NixOS unstable, ${pkgs.stdenv.hostPlatform.system})
    Desktop environment: ${desktopName}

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
in {
  assertions = [
    {
      assertion = builtins.isString hostname && hostname != "";
      message = "A non-empty hostname is required for AI agent instructions.";
    }
  ];

  nixfiles.ai.instructions = aiAgentsInstruction;
}
