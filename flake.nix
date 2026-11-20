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
    home-manager,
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
    homeHosts = nixpkgs.lib.filterAttrs (_: host: host ? homeModule) hosts;

    mkNixos = _: host:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs outputs;};
        modules = [host.nixosModule];
      };

    mkHome = hostname: host:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [host.homeModule];
        extraSpecialArgs = {
          inherit inputs outputs hostname;
          sources = pkgs.callPackage ./_sources/generated.nix {};
        };
      };
  in {
    nixosModules = import ./modules/nixos;
    homeManagerModules = import ./modules/home-manager;

    nixosConfigurations = nixpkgs.lib.mapAttrs mkNixos hosts;
    homeConfigurations =
      nixpkgs.lib.mapAttrs' (
        hostname: host: nixpkgs.lib.nameValuePair "${env.username}@${hostname}" (mkHome hostname host)
      )
      homeHosts;

    checks.${system} =
      nixpkgs.lib.mapAttrs' (
        hostname: _:
          nixpkgs.lib.nameValuePair "home-manager-${nixpkgs.lib.removePrefix "sebastian-laptop-" hostname}"
          self.homeConfigurations."${env.username}@${hostname}".activationPackage
      )
      homeHosts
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
    apps.${system} = {
      update = {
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

      # `nix run .#vm-start -- <host>`: runs the host's build-vm variant in the
      # background as the user unit nixos-vm-<host>; the serial console goes to the journal.
      vm-start = {
        type = "app";
        program = nixpkgs.lib.getExe (pkgs.writeShellApplication {
          name = "vm-start";
          runtimeInputs = [pkgs.git pkgs.jq];
          text = ''
            host="''${1:?usage: vm-start <host>}"
            unit="nixos-vm-$host"
            if systemctl --user is-active --quiet "$unit"; then
              echo "$unit is already running" >&2
              exit 1
            fi

            cd "$(git rev-parse --show-toplevel)"
            vm=$(nix build --no-link --print-out-paths ".#nixosConfigurations.$host.config.system.build.vm")
            port=$(nix eval --json ".#nixosConfigurations.$host.config.virtualisation.vmVariant.virtualisation.forwardPorts" \
              | jq -r 'map(select(.guest.port == 22)) | first | .host.port // empty')

            systemd-run --user --quiet --collect --unit="$unit" "$vm/bin/run-$host-vm"
            echo "Started $unit"
            echo "  console: journalctl --user -u $unit -f"
            if [ -n "$port" ]; then
              echo "  ssh:     ssh -p $port sebastian@localhost"
            fi
            echo "  stop:    nix run .#vm-stop -- $host"
          '';
        });
      };

      # `nix run .#vm-stop -- <host>`: powers the VM off over SSH, killing QEMU
      # only if the guest has not shut down within a minute.
      vm-stop = {
        type = "app";
        program = nixpkgs.lib.getExe (pkgs.writeShellApplication {
          name = "vm-stop";
          runtimeInputs = [pkgs.git pkgs.jq pkgs.openssh];
          text = ''
            host="''${1:?usage: vm-stop <host>}"
            unit="nixos-vm-$host"
            if ! systemctl --user is-active --quiet "$unit"; then
              echo "$unit is not running" >&2
              exit 1
            fi

            cd "$(git rev-parse --show-toplevel)"
            port=$(nix eval --json ".#nixosConfigurations.$host.config.virtualisation.vmVariant.virtualisation.forwardPorts" \
              | jq -r 'map(select(.guest.port == 22)) | first | .host.port // empty')

            if [ -n "$port" ]; then
              # Host keys change whenever the VM disk is recreated.
              ssh -p "$port" -o BatchMode=yes -o ConnectTimeout=5 \
                -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=QUIET \
                sebastian@localhost sudo poweroff || true
              for _ in $(seq 60); do
                systemctl --user is-active --quiet "$unit" || {
                  echo "$unit powered off"
                  exit 0
                }
                sleep 1
              done
            fi

            echo "$unit did not power off; stopping QEMU" >&2
            systemctl --user stop "$unit"
          '';
        });
      };
    };
  };
}
