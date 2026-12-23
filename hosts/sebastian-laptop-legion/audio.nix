let
  cubic = volume: volume * volume * volume;
  gain = name: volume: {
    type = "builtin";
    label = "linear";
    inherit name;
    control = {
      Mult = cubic volume;
      Add = 0.0;
    };
  };
in {
  # Redmi Buds 5: the right earbud is quieter, so turn the left one down.
  services.pipewire.wireplumber.extraConfig."51-redmi-buds-5-balance"."monitor.bluez.rules" = [
    {
      matches = [
        {
          "node.name" = "~bluez_output.9C_49_52_E8_4C_8E.*";
          "api.bluez5.profile" = "a2dp-sink"; # Calls (HFP) are mono.
        }
      ];
      actions.update-props."audioconvert.filter-graph.0" = builtins.toJSON {
        nodes = [
          (gain "left" 0.67)
          (gain "right" 1.0)
        ];
        inputs = ["left:In" "right:In"];
        outputs = ["left:Out" "right:Out"];
      };
    }
  ];
}
