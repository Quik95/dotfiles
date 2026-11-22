{
  config,
  lib,
  pkgs,
  sources,
  ...
}: let
  ompModelPresetsData = {
    gpt = {
      default = "openai-codex/gpt-6.2-sol:medium";
      task = "openai-codex/gpt-6.2-sol:medium";
      smol = "openai-codex/gpt-6.1-terra:medium";
      tiny = "openai-codex/gpt-6.1-terra:medium";
      slow = "openai-codex/gpt-6.2-sol:high";
      plan = "openai-codex/gpt-6.2-sol:xhigh";
      commit = "openai-codex/gpt-6.1-terra:medium";
      vision = "openai-codex/gpt-6.1-terra:medium";
    };
    claude = {
      default = "anthropic/claude-opus-5-5:medium";
      task = "anthropic/claude-opus-5-5:medium";
      smol = "openai-codex/gpt-6.1-terra:medium";
      tiny = "openai-codex/gpt-6.1-terra:medium";
      slow = "anthropic/claude-opus-5-5:high";
      plan = "anthropic/claude-opus-5-5:high";
      advisor = "openai-codex/gpt-6.1-terra:medium";
      commit = "openai-codex/gpt-6.1-terra:medium";
      vision = "openai-codex/gpt-6.1-terra:medium";
    };
  };
  ompModelPresetsFile = (pkgs.formats.json {}).generate "omp-model-presets.json" ompModelPresetsData;
  ompModelPresetsPath = "${config.home.homeDirectory}/.omp/agent/model-presets.json";
  ompModelPresetsActivePath = "${config.home.homeDirectory}/.omp/agent/model-presets.active";
in {
  home.file.".omp/plugins/node_modules/@ahrzb/omp-model-presets".source = sources.omp-model-presets.src;
  home.file.".omp/plugins/package.json".text = builtins.toJSON {
    name = "omp-plugins";
    private = true;
    dependencies = {
      "@ahrzb/omp-model-presets" = "^${sources.omp-model-presets.version}";
    };
  };
  home.file.".omp/plugins/omp-plugins.lock.json".text = builtins.toJSON {
    plugins = {
      "@ahrzb/omp-model-presets" = {
        version = sources.omp-model-presets.version;
        enabledFeatures = null;
        enabled = true;
      };
    };
    settings = {};
  };

  home.activation.installOmpModelPresets = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [[ ! -v DRY_RUN ]]; then
      install -d -m 0755 "$(dirname "${ompModelPresetsPath}")"
      rm -f "${ompModelPresetsPath}"
      install -m 0644 "${ompModelPresetsFile}" "${ompModelPresetsPath}"
      if [[ ! -f "${ompModelPresetsActivePath}" ]]; then
        echo "gpt" > "${ompModelPresetsActivePath}"
      fi
    fi
  '';
}
