{
  pkgs,
  lib,
  config,
  ...
}: let
  dropboxPath = "${config.home.homeDirectory}/Dropbox";

  start = pkgs.writeShellApplication {
    name = "maestral-start";
    runtimeInputs = [pkgs.glib.bin pkgs.maestral pkgs.systemd];
    text = ''
      gdbus wait --session --activate org.freedesktop.secrets --timeout 60 org.freedesktop.secrets

      items=$(busctl --user call org.freedesktop.secrets /org/freedesktop/secrets \
        org.freedesktop.Secret.Service SearchItems 'a{ss}' 1 service Maestral)
      if [ "$items" = "aoao 0 0" ]; then
        echo "No Dropbox token in the Secret Service. Run: maestral auth link && systemctl --user restart maestral" >&2
        exit 78
      fi

      exec maestral start -f
    '';
  };
in {
  home.packages = [pkgs.maestral];

  home.activation.setMaestralDropboxDir = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run ${pkgs.maestral}/bin/maestral config set path "${dropboxPath}"
  '';

  systemd.user.services.maestral = {
    Unit = {
      Description = "Maestral daemon";
      After = ["graphical-session.target" "plasma-kwallet-pam.service"];
      PartOf = ["graphical-session.target"];
    };
    Install = {
      WantedBy = ["graphical-session.target"];
    };
    Service = {
      ExecStart = lib.getExe start;
      ExecStop = "${pkgs.maestral}/bin/maestral stop";
      Restart = "on-failure";
      RestartPreventExitStatus = 78;
      Nice = 10;
    };
  };
}
