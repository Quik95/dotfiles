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
      url = "github:Muddyblack/tidesi";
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

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "";
      };
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nur,
    git-hooks,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    inherit (nixpkgs) lib;
    env = import ./lib/env.nix;
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [nur.overlays.default];
    };
    wrapWithSecrets = import ./lib/wrap-with-secrets.nix {inherit pkgs lib;};
    preCommit = import ./nix/git-hooks.nix {inherit self git-hooks system;};
    inherit (self) outputs;
    hosts = {
      sebastian-laptop-legion = {
        nixosModule = ./hosts/sebastian-laptop-legion;
        homeModule = ./home/${env.username}/sebastian-laptop-legion.nix;
      };
      vps = {
        nixosModule = ./hosts/vps;
      };
    };
    # Hosts without `homeModule` get no Home Manager profile or check.
    homeHosts = lib.filterAttrs (_: host: host ? homeModule) hosts;

    mkNixos = _: host:
      lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs outputs env;};
        modules = [host.nixosModule];
      };

    mkHome = hostname: host:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [host.homeModule];
        extraSpecialArgs = {
          inherit inputs outputs hostname env wrapWithSecrets;
          sources = pkgs.callPackage ./_sources/generated.nix {};
        };
      };
  in {
    nixosModules = import ./modules/nixos;
    homeManagerModules = import ./modules/home-manager;

    nixosConfigurations = lib.mapAttrs mkNixos hosts;
    homeConfigurations =
      lib.mapAttrs' (
        hostname: host: lib.nameValuePair "${env.username}@${hostname}" (mkHome hostname host)
      )
      homeHosts;

    checks.${system} = import ./nix/checks.nix {
      inherit self pkgs lib env homeHosts preCommit;
    };

    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShellNoCC {
      inherit (preCommit) shellHook;
      packages = preCommit.enabledPackages;
    };

    apps.${system} = import ./nix/apps.nix {
      inherit pkgs lib env;
    };
  };
}
