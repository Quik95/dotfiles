{
  pkgs,
  env,
  ...
}: {
  programs.gh = {
    enable = true;

    gitCredentialHelper.enable = false;

    extensions = [pkgs.gh-actions-lock];

    settings = {
      git_protocol = "ssh";
      editor = env.editor;
      prompt = "enabled";
    };
  };
}
