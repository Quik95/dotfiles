{
  config,
  env,
  ...
}: let
  ifTheyExist = groups: builtins.filter (group: builtins.hasAttr group config.users.groups) groups;
in {
  users.users.${env.username} = {
    isNormalUser = true;
    description = env.fullName;
    extraGroups = ifTheyExist ["networkmanager" "wheel" "i2c"];
    openssh.authorizedKeys.keyFiles = [./ssh.pub];
  };
}
