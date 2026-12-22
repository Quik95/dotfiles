{
  config,
  inputs,
  ...
}: {
  imports = [inputs.neko-rs.homeModules.nekors];

  # nekors draws through zwlr_layer_shell_v1, which mutter does not implement,
  # and it is fed cursor positions by its companion KWin script.
  services.nekors = {
    enable = true;
    extraArgs = ["--scale" "1"];
  };

  # The module links the script but leaves kwinrc to plasma-manager.
  programs.plasma.configFile.kwinrc.Plugins.nekorsEnabled = config.services.nekors.enable;
}
