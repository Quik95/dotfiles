{...}: {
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
      # keyd grabs the keyboards, so the kernel sees SysRq only from its
      # virtual device, and the built-in Fn+S macro drops Alt too early.
      # Hold Ctrl+Alt+S, then press the SysRq command key.
      settings."control+alt".s = "A-sysrq";
    };
  };

  # keyd installs `exit` as its SIGTERM handler, so a normal stop ends with
  # exit code 15 instead of a signal and systemd marks the unit failed.
  systemd.services.keyd.serviceConfig.SuccessExitStatus = "15";
}
