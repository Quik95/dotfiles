{lib, ...}: {
  options.nixfiles.ai.instructions = lib.mkOption {
    type = lib.types.str;
    description = "Shared system instructions for AI coding agents.";
  };
}
