{
  description = "OldUser101 NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lic = {
      url = "git+https://git.ngill.net/lic.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ngill_net = {
      url = "git+https://git.ngill.net/personal-site.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "git+https://git.ngill.net/niri.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nlock = {
      url = "git+https://git.ngill.net/nlock.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nqdc = {
      url = "git+https://git.ngill.net/nqdc.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wl-overlay = {
      url = "git+https://git.ngill.net/wl-overlay.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wl-overlay_cava = {
      url = "git+https://git.ngill.net/wl-overlay_cava.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    way-edges.url = "github:way-edges/way-edges/0.12.1";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mango = {
      url = "github:OldUser101/mango/d171cbb8c1184ca1bdb3164ac8fb52689d54ac38";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sway = {
      url = "github:OldUser101/sway";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      inputs = self.inputs;

      system = "x86_64-linux";
      lib = nixpkgs.lib;

      overlays = [
        inputs.niri.overlays.default
        inputs.nqdc.overlays.nqdc
        inputs.nlock.overlays.nlock
        inputs.sway.overlays.sway-unwrapped
        inputs.wl-overlay.overlays.wl-overlay
        inputs.wl-overlay_cava.overlays.wl-overlay_cava
      ]
      ++ (import ./overlays { inherit system inputs; });

      pkgs = import nixpkgs {
        inherit system overlays;
        config = {
          problems.handlers = {
            "gtk+".broken = "ignore";
          };
          allowUnfree = true;
        };
      };

      util = import ./lib {
        inherit
          system
          inputs
          pkgs
          home-manager
          lib
          ;
      };

      inherit (util) systems;

      preCommitCheck = inputs.git-hooks.lib.${system}.run {
        src = ./.;
        hooks.nixfmt.enable = true;
      };
    in
    {
      nixosConfigurations = {
        natha-e2hyref = systems.mkSystem {
          inherit system;
          name = "natha-e2hyref";
          stateVersion = "26.05";
        };

        natha-76k4epg = systems.mkSystem {
          inherit system;
          name = "natha-76k4epg";
          stateVersion = "25.11";
        };

        natha-5334qwx = systems.mkSystem {
          inherit system;
          name = "natha-5334qwx";
          stateVersion = "25.11";
        };

        natha-sdafwca = systems.mkSystem {
          inherit system;
          name = "natha-sdafwca";
          stateVersion = "26.05";
        };
      };

      packages.${system}.gen-suffix = pkgs.stdenv.mkDerivation {
        name = "gen-suffix";

        src = ./.;

        buildInputs = with pkgs; [
          gcc
          gnumake
        ];

        buildPhase = ''
          make tools/gen-suffix
        '';

        installPhase = ''
          mkdir -p $out/bin
          cp tools/gen-suffix $out/bin/
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        inherit (preCommitCheck) shellHook;
        buildInputs = [
          self.packages.${system}.gen-suffix
        ]
        ++ preCommitCheck.enabledPackages;
      };

      hydraJobs.${system} = {
        # build against the same nixpkgs instance used for the rest of the system
        inherit (pkgs)
          niri
          nlock
          nqdc
          wl-overlay
          wl-overlay_cava
          ;
      };
    };
}
