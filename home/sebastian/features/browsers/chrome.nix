{
  config,
  lib,
  ...
}: let
  useVulkan = !config.nixfiles.hardware.nvidia.enable;
  features =
    [
      "TouchpadOverscrollHistoryNavigation"
      "AcceleratedVideoDecodeLinuxZeroCopyGL"
      "AcceleratedVideoEncoder"
      "VaapiIgnoreDriverChecks"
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
        "--enable-gpu-rasterization"
        "--enable-experimental-web-platform-features"
        "--use-gl=angle"
      ]
      ++ lib.optionals useVulkan ["--use-angle=vulkan"];
  };
}
