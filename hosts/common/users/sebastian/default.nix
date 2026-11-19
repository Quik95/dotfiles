{
  config,
  lib,
  ...
}: let
  env = import ../../../../shared/env.nix;
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in {
  users.users.${env.username} = {
    isNormalUser = true;
    description = "Sebastian Bartoszewicz";
    extraGroups = ifTheyExist ["networkmanager" "wheel" "i2c"];
    openssh.authorizedKeys.keys = lib.splitString "\n" (lib.removeSuffix "\n" (builtins.readFile ../../../../home/sebastian/ssh.pub));
  };
}
