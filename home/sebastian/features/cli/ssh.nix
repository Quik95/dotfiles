{config, ...}: {
  sops.secrets = {
    identity-public-key = {
      sopsFile = ../../secrets/id_ed25519.yaml;
      path = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
    };

    identity-private-key = {
      sopsFile = ../../secrets/id_ed25519.yaml;
      path = "${config.home.homeDirectory}/.ssh/id_ed25519";
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = "yes";
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "${config.home.homeDirectory}/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "${config.home.homeDirectory}/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };
  };
}
