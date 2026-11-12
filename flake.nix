{
  description = "NixOS and Home Manager configurations for sebastian's laptops";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.inputs.systems.follows = "llm-agents/systems";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nur.follows = "nur";
        flake-parts.follows = "llm-agents/flake-parts";
      };
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };
    picard-plugin-fanarttv = {
      url = "git+https://git.sr.ht/~phw/picard-plugin-fanarttv?ref=main";
      flake = false;
    };

    picard-plugin-lrclib = {
      url = "git+https://git.sr.ht/~phw/picard-plugin-lrclib?ref=main";
      flake = false;
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cloakbrowser = {
      url = "github:CloakHQ/CloakBrowser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    omp = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "llm-agents/flake-parts";
      };
    };

    neko-rs = {
      url = "github:Quik95/neko-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tidesi = {
      url = "github:Muddyblack/tidesi/v4.0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    gnome-ai-usage = {
      url = "github:Quik95/gnome-ai-usage";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.tidesi.follows = "tidesi";
    };

    typst-skills = {
      url = "github:apcamargo/typst-skills";
      flake = false;
    };

    opencode-power-pack = {
      url = "github:waybarrios/opencode-power-pack";
      flake = false;
    };

    ast-grep-skill = {
      url = "github:ast-grep/agent-skill";
      flake = false;
    };

    bigboss-skills = {
      url = "github:0xbigboss/claude-code";
      flake = false;
    };

    wshobson-agents = {
      url = "github:wshobson/agents";
      flake = false;
    };

    humanizer-skill = {
      url = "github:blader/humanizer";
      flake = false;
    };

    humanizer-pl-skill = {
      url = "github:pielas-activy/humanizer-pl";
      flake = false;
    };

    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nix-index-database,
    home-manager,
    sops-nix,
    nur,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    env = import ./shared/env.nix;
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [nur.overlays.default];
    };
    hosts = {
      sebastian-laptop-legion = {
        nixosModule = ./nixos/hosts/sebastian-laptop-legion/configuration.nix;
        homeModule = ./home-manager/hosts/sebastian-laptop-legion.nix;
      };
    };

    mkNixos = _: host:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs;};
        modules = [
          sops-nix.nixosModules.sops
          nix-index-database.nixosModules.default
          ./modules/nixos.nix
          host.nixosModule
        ];
      };

    mkHome = hostname: host:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home-manager/home.nix
          ./modules/home-standalone.nix
          host.homeModule
        ];
        extraSpecialArgs = {
          inherit inputs hostname;
          sources = pkgs.callPackage ./_sources/generated.nix {};
        };
      };
  in {
    nixosConfigurations = nixpkgs.lib.mapAttrs mkNixos hosts;
    homeConfigurations =
      nixpkgs.lib.mapAttrs' (
        hostname: host: nixpkgs.lib.nameValuePair "${env.username}@${hostname}" (mkHome hostname host)
      )
      hosts;

    checks.${system} =
      nixpkgs.lib.mapAttrs' (
        hostname: _:
          nixpkgs.lib.nameValuePair "home-manager-${nixpkgs.lib.removePrefix "sebastian-laptop-" hostname}"
          self.homeConfigurations."${env.username}@${hostname}".activationPackage
      )
      hosts
      // {
        formatting = pkgs.runCommand "check-formatting" {} ''
          ${pkgs.alejandra}/bin/alejandra --check --quiet ${self}
          touch "$out"
        '';

        actionlint =
          pkgs.runCommand "check-actionlint" {
            nativeBuildInputs = [pkgs.actionlint pkgs.shellcheck];
          } ''
            actionlint -color ${self}/.github/workflows/*.yml
            touch "$out"
          '';

        zizmor =
          pkgs.runCommand "check-zizmor" {
            nativeBuildInputs = [pkgs.zizmor pkgs.git];
          } ''
            # zizmor only reads .github/workflows/actions.lock inside a Git root,
            # and the flake source has no .git, so audit a copy turned into one.
            cp -r ${self}/.github .github
            chmod -R u+w .github
            git init --quiet
            zizmor --offline --persona=regular --no-progress .github/workflows
            touch "$out"
          '';
      };

    formatter.${system} = pkgs.alejandra;

    # `nix flake update` has no hooks, so nvfetcher sources are bumped alongside it here.
    apps.${system}.update = {
      type = "app";
      program = nixpkgs.lib.getExe (pkgs.writeShellApplication {
        name = "update";
        runtimeInputs = [pkgs.git pkgs.nvfetcher pkgs.alejandra];
        text = ''
          cd "$(git rev-parse --show-toplevel)"
          nix flake update
          nvfetcher
          alejandra --quiet _sources
        '';
      });
    };
  };
}
