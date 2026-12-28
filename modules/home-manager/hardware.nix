{
  config,
  lib,
  ...
}: let
  cfg = config.nixfiles.hardware.display;
  primary = cfg.monitors.${(lib.head cfg.layouts).primary};

  # Logical sizes differ per desktop because the scales do, so layouts are
  # declared relative to the primary monitor and resolved to coordinates here.
  place = layout: let
    resolve = name: let
      monitor = cfg.monitors.${name};
      scale = monitor.scale.${config.desktop};
    in
      monitor
      // {
        inherit scale;
        logicalWidth = builtins.ceil (monitor.width / (scale * 1.0));
        logicalHeight = builtins.ceil (monitor.height / (scale * 1.0));
      };
    first = resolve layout.primary;
    second = resolve layout.secondary.monitor;
    inherit (layout.secondary) side align;

    along = size: let
      free = first.${size} - second.${size};
    in
      {
        start = 0;
        center = builtins.floor (free / 2.0);
        end = free;
      }
      .${
        align
      };
    offset =
      {
        above = {
          x = along "logicalWidth";
          y = -second.logicalHeight;
        };
        below = {
          x = along "logicalWidth";
          y = first.logicalHeight;
        };
        left = {
          x = -second.logicalWidth;
          y = along "logicalHeight";
        };
        right = {
          x = first.logicalWidth;
          y = along "logicalHeight";
        };
      }
      .${
        side
      };
    # Keep the top-left corner of the whole layout at 0,0.
    origin = lib.mapAttrs (_: lib.min 0) offset;
  in
    if layout.secondary == null
    then [
      (first
        // {
          x = 0;
          y = 0;
        })
    ]
    else [
      (first
        // {
          x = -origin.x;
          y = -origin.y;
        })
      (second
        // {
          x = offset.x - origin.x;
          y = offset.y - origin.y;
        })
    ];
in {
  options.nixfiles.hardware = {
    nvidia = {
      enable = lib.mkEnableOption "NVIDIA GPU workarounds in Home Manager modules";
    };

    display = {
      width = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1920;
        description = "Horizontal resolution of the primary display in pixels.";
      };

      height = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1080;
        description = "Vertical resolution of the primary display in pixels.";
      };

      scale = lib.mkOption {
        type = lib.types.numbers.positive;
        default = 1;
        description = "Scale of the primary display under the current desktop.";
      };

      maxCount = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Largest number of displays used at once, including the built-in one.";
      };

      monitors = lib.mkOption {
        default = {};
        description = "Known monitors by name, referenced from layouts.";
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            width = lib.mkOption {
              type = lib.types.ints.positive;
              description = "Horizontal resolution in pixels.";
            };
            height = lib.mkOption {
              type = lib.types.ints.positive;
              description = "Vertical resolution in pixels.";
            };
            refreshRate = lib.mkOption {
              type = lib.types.numbers.positive;
              description = "Refresh rate in hertz; mutter needs it within 0.001 of the real one.";
            };
            scale = lib.genAttrs ["plasma" "gnome"] (desktop:
              lib.mkOption {
                type = lib.types.numbers.positive;
                default = 1;
                description = "Scale under ${desktop}; the two support different fractional scales.";
              });
            identities = lib.mkOption {
              description = "Every way the monitor can show up, for example per GPU mode.";
              type = lib.types.nonEmptyListOf (lib.types.submodule {
                options = {
                  connector = lib.mkOption {
                    type = lib.types.str;
                    example = "HDMI-A-1";
                    description = "Kernel connector name.";
                  };
                  vendor = lib.mkOption {
                    type = lib.types.str;
                    description = "EDID manufacturer code.";
                  };
                  product = lib.mkOption {
                    type = lib.types.str;
                    description = "EDID product name.";
                  };
                  serial = lib.mkOption {
                    type = lib.types.str;
                    default = "0x00000000";
                    description = "EDID serial string, or the numeric serial in hexadecimal.";
                  };
                };
              });
            };
          };
        });
      };

      layouts = lib.mkOption {
        default = [];
        description = "Layout for each set of connected monitors, shared by all desktops; other sets are left to the desktop. The primary monitor of the first layout provides the defaults of display.width, height and scale.";
        type = lib.types.listOf (lib.types.submodule {
          options = {
            primary = lib.mkOption {
              type = lib.types.str;
              description = "Name of the primary monitor.";
            };
            secondary = lib.mkOption {
              default = null;
              description = "Second monitor, placed relative to the primary one.";
              type = lib.types.nullOr (lib.types.submodule {
                options = {
                  monitor = lib.mkOption {
                    type = lib.types.str;
                    description = "Name of the monitor.";
                  };
                  side = lib.mkOption {
                    type = lib.types.enum ["above" "below" "left" "right"];
                    description = "Side of the primary monitor it stands on.";
                  };
                  align = lib.mkOption {
                    type = lib.types.enum ["start" "center" "end"];
                    default = "center";
                    description = "Alignment along the shared edge; start is left or top.";
                  };
                };
              });
            };
          };
        });
      };

      placedLayouts = lib.mkOption {
        type = lib.types.listOf (lib.types.listOf lib.types.attrs);
        internal = true;
        readOnly = true;
        description = "Layouts with scales and logical positions resolved for the current desktop, primary monitor first.";
      };
    };
  };

  config.assertions = [
    {
      assertion = cfg.layouts == [] || config.desktop != null;
      message = "nixfiles.hardware.display.layouts needs a desktop; import features/desktop/plasma or features/desktop/gnome.";
    }
  ];

  config.nixfiles.hardware.display = lib.mkMerge [
    {placedLayouts = map place cfg.layouts;}
    (lib.mkIf (cfg.layouts != []) {
      width = lib.mkDefault primary.width;
      height = lib.mkDefault primary.height;
      scale = lib.mkDefault primary.scale.${config.desktop};
      maxCount = lib.mkDefault (lib.foldl' lib.max 1 (map lib.length cfg.placedLayouts));
    })
  ];
}
