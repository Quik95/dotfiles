let
  env = import ../../../../shared/env.nix;
in {
  users.users.${env.username} = {
    isNormalUser = true;
    description = "Sebastian Bartoszewicz";
    extraGroups = ["networkmanager" "wheel" "i2c"];
  };
}
