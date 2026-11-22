{
  pkgs,
  lib,
  config,
  aiAgentsSystemInstruction,
  ...
}: let
  wrapWithSecrets = import ./wrap-with-secrets.nix {inherit pkgs lib;};
  context7 = wrapWithSecrets {
    pkg = pkgs.context7-mcp;
    binary = "context7-mcp";
    vars.CONTEXT7_API_KEY = config.sops.secrets."CONTEXT7_API_KEY".path;
  };
  antigravityWrapped = pkgs.symlinkJoin {
    name = "antigravity-cli-wrapped";
    paths = [pkgs.antigravity-cli];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram "$out/bin/agy" \
        --prefix PATH : "${lib.makeBinPath [pkgs.python3]}"
    '';
  };
  agyStatusLine = pkgs.writeShellApplication {
    name = "agy-statusline";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gawk
      pkgs.git
      pkgs.jq
    ];
    text = builtins.readFile ./agy-statusline.sh;
  };
in {
  programs.antigravity-cli = {
    enable = true;
    package = antigravityWrapped;
    mutableSettings = true;
    enableMcpIntegration = true;
    mcpServers.context7 = lib.mkForce {
      command = lib.getExe' context7 "context7-mcp";
    };
    context.AGENTS = aiAgentsSystemInstruction;
    settings = {
      toolPermission = "always-proceed";
      artifactReviewPolicy = "always-proceed";
      enableTerminalSandbox = false;
      allowNonWorkspaceAccess = true;
      colorScheme = "terminal";
      verbosity = "high";
      editorMode = "vim";
      vimInsertFirst = true;
      altScreenMode = "default";
      copyOnSelect = false;
      notifications = true;
      showTips = true;
      showFeedbackSurvey = false;
      statusLine = {
        type = "command";
        command = lib.getExe agyStatusLine;
      };
    };
  };
}
