{pkgs, ...}: {
  sops.secrets."CONTEXT7_API_KEY" = {
    sopsFile = ../../secrets/env-secrets.yaml;
    key = "CONTEXT7_API_KEY";
    format = "yaml";
  };

  home.packages = [
    pkgs.ast-grep
  ];

  programs.mcp = {
    enable = true;
    servers = {
      nixos = {
        command = "nix";
        args = ["run" "github:utensils/mcp-nixos" "--"];
      };
      context7 = {
        url = "https://mcp.context7.com/mcp";
        headers = {
          Authorization = "Bearer \${CONTEXT7_API_KEY}";
        };
      };
    };
  };
}
