{lib, ...}: {
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = ["*"];
      settings.main = {
        # Keep keyboard remaps compositor-agnostic.
        capslock = "esc";
        esc = "capslock";
        print = "compose";
        f23 = "rightcontrol";
        "leftmeta+leftshift+f23" = "rightcontrol";
      };
    };
  };

  users.groups.keyd = {};

  systemd.services.keyd.serviceConfig = {
    # keyd calls setgid, which the unit's syscall filter would kill it for.
    Group = "keyd";
    SystemCallFilter = lib.mkAfter ["setgid"];

    # keyd installs `exit` as its SIGTERM handler, so a normal stop ends with
    # exit code 15 instead of a signal and systemd marks the unit failed.
    SuccessExitStatus = "15";
  };
}
