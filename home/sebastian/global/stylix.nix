{config, ...}: {
  stylix = {
    enable = true;
    autoEnable = false;
    base16Scheme = "${config.stylix.inputs.tinted-schemes}/base24/purple-rain.yaml";
    fonts.sizes = {
      applications = 11;
      desktop = 9;
      popups = 9;
      terminal = 11;
    };
  };
}
