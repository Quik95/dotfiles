{
  config,
  lib,
  ...
}: let
  useVulkan = !config.nixfiles.hardware.nvidia.enable;
  features =
    [
      "UseOzonePlatform"
      "TouchGestures"
      "TouchpadOverscrollHistoryNavigation"
      "AcceleratedVideoDecodeLinuxZeroCopyGL"
      "AcceleratedVideoEncoder"
      "VaapiIgnoreDriverChecks"
      "UseMultiPlaneFormatForHardwareVideo"
    ]
    ++ lib.optionals useVulkan [
      "Vulkan"
      "VulkanFromANGLE"
      "DefaultANGLEVulkan"
    ];
in {
  programs.google-chrome = {
    enable = true;
    commandLineArgs =
      [
        "--gtk-version=4"
        "--ignore-gpu-blocklist"
        "--enable-features=${lib.concatStringsSep "," features}"
        "--disable-features=GlobalShortcutsPortal"
        "--ozone-platform=wayland"
        "--ozone-platform-hint=auto"
        "--enable-gpu-rasterization"
        "--enable-experimental-web-platform-features"
        "--use-gl=angle"
      ]
      ++ lib.optionals useVulkan ["--use-angle=vulkan"];
  };
}
