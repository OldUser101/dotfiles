{
  description = "OldUser101 NixOS configuration";

  outputs =
    {
      self,
      ...
    }@args:
    let
      inputs = import ./.tack {
        overrides = args.tackOverrides or { };
      };

      inherit (inputs) nixpkgs home-manager;

      system = "x86_64-linux";
      lib = nixpkgs.lib;

      overlays = [
        inputs.nlock.overlays.nlock
        inputs.onyx.overlays.onyx
        inputs.sway.overlays.sway-unwrapped
        inputs.wl-overlay.overlays.wl-overlay
        inputs.wl-overlay_cava.overlays.wl-overlay_cava
        inputs.nqdc.overlays.nqdc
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

      hosts = {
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

        natha-vrdhq85 = systems.mkSystem {
          inherit system;
          name = "natha-vrdhq85";
          stateVersion = "26.05";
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
    in
    {
      nixosConfigurations = hosts;

      hydraJobs = pkgs.lib.mapAttrs (_: cfg: cfg.config.system.build.toplevel) hosts;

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
    };
}
