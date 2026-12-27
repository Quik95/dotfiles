{
  pkgs,
  lib,
  config,
  ...
}: let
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
    text = builtins.readFile ./statusline.sh;
  };
in {
  home.packages = [pkgs.antigravity-hub];

  programs.antigravity-cli = {
    enable = true;
    package = antigravityWrapped;
    mutableSettings = true;
    enableMcpIntegration = true;
    context.AGENTS = config.nixfiles.ai.instructions;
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
