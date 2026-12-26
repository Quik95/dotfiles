{
  pkgs,
  config,
  lib,
  ...
}: let
  isPlasma = config.desktop == "plasma";
  gpgHome = "${config.xdg.dataHome}/gnupg";
in {
  home.sessionVariables.GNUPGHOME = gpgHome;

  sops.secrets = {
    gitlab-cs-put-gpg-public-key = {
      sopsFile = ../../../secrets/gitlab-cs-put-gpg-key.yaml;
      path = "${gpgHome}/gitlab-cs-put-public-key.asc";
    };

    gitlab-cs-put-gpg-private-key = {
      sopsFile = ../../../secrets/gitlab-cs-put-gpg-key.yaml;
      path = "${gpgHome}/gitlab-cs-put-private-key.asc";
    };

    master-public-gpg-key = {
      sopsFile = ../../../secrets/master-gpg-key.yaml;
      path = "${gpgHome}/master-public-key.asc";
    };

    master-private-gpg-key = {
      sopsFile = ../../../secrets/master-gpg-key.yaml;
      path = "${gpgHome}/master-private-key.asc";
    };
  };

  programs.gpg = {
    enable = true;
    homedir = gpgHome;
  };

  services.gpg-agent = {
    enable = true;
    enableFishIntegration = true;
    # Plasma runs OpenSSH's own agent with ksshaskpass (hosts/common/optional/desktop/plasma);
    # GNOME lets gpg-agent serve SSH keys.
    enableSshSupport = !isPlasma;
    defaultCacheTtl = 28800;
    maxCacheTtl = 28800;
    pinentry.package =
      if isPlasma
      then pkgs.pinentry-qt
      else pkgs.pinentry-gnome3;
  };

  # pinentry-qt ignores the Secret Service on KDE unless this is set. KWallet, unlocked by PAM
  # at login, then supplies saved passphrases whenever the agent's cache expires.
  systemd.user.services.gpg-agent.Service.Environment =
    lib.mkIf isPlasma ["PINENTRY_KDE_USE_WALLET=1"];

  systemd.user.services.gpg-import-keys = {
    Unit = {
      Description = "Import GPG keys after SOPS decryption";
      Requires = ["sops-nix.service"];
      After = ["sops-nix.service"];
    };
    Service = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "import-gpg-keys" ''
        set -euo pipefail
        for key in \
          ${config.sops.secrets.master-public-gpg-key.path} \
          ${config.sops.secrets.master-private-gpg-key.path} \
          ${config.sops.secrets.gitlab-cs-put-gpg-public-key.path} \
          ${config.sops.secrets.gitlab-cs-put-gpg-private-key.path}; do
          ${pkgs.gnupg}/bin/gpg --homedir ${config.programs.gpg.homedir} --import "$key"
        done
      '';
      RemainAfterExit = true;
    };
    Install.WantedBy = ["graphical-session-pre.target"];
  };
}
