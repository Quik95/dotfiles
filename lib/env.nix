let
  username = "sebastian";
in {
  inherit username;
  homeDirectory = "/home/${username}";

  editor = "nvim";
  visual = "nvim";
  terminal = "ghostty";
  pager = "bat";
  browser = "firefox";
  phoneDeviceId = "509f37abcafb46e6bb3dde9fc301c07d";
}
