{lib, ...}: {
  options.nixfiles.ai.instructions = {
    base = lib.mkOption {
      type = lib.types.str;
      description = "Shared system instructions for AI coding agents, without tool-specific sections.";
    };
    system = lib.mkOption {
      type = lib.types.str;
      description = "Full system instructions for AI coding agents that use agent-browser.";
    };
  };
}
