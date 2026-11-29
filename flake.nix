{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flatwork-ui = {
      url = "github:jurrebuunk/flatwork-ui";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    linux-surface = {
      # Pinned to match the kernelVersion/patchSeries baked into
      # hosts/surface3/core/surface-kernel.nix. Bump both together.
      url = "github:linux-surface/linux-surface/8c62d84193a38bd097238b192a4f7262db8a9f7e";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      mkQuickshellHost = host: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          inherit (inputs) linux-surface;
          theme = inputs.flatwork-ui.lib.themes.default;
        };
        modules = [ (./hosts + "/${host}/quickshell.nix") ];
      };
    in
    {
      nixosModules.niri-quickshell = ./modules/desktop/niri-quickshell;
      homeManagerModules.niri-quickshell = ./home/desktop/niri-quickshell;

      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          desktop = import ./modules/desktop/niri-quickshell/package.nix {
            inherit pkgs;
            theme = inputs.flatwork-ui.lib.themes.default;
          };
        in { quickshell-desktop = desktop.shell; }
      );

      checks = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system}; in {
          quickshell-backend = pkgs.runCommand "quickshell-backend-tests" { nativeBuildInputs = [ pkgs.python3 ]; } ''
            cp ${./modules/desktop/niri-quickshell/backend.py} backend.py
            cp ${./modules/desktop/niri-quickshell/test_backend.py} test_backend.py
            python3 -m unittest -v test_backend
            touch "$out"
          '';
          quickshell-niri-config =
            let
              desktop = import ./modules/desktop/niri-quickshell/package.nix {
                inherit pkgs;
                theme = inputs.flatwork-ui.lib.themes.default;
              };
              niriConfig = pkgs.callPackage ./home/desktop/niri-quickshell/niri-config.nix {
                theme = inputs.flatwork-ui.lib.themes.default;
                shellCommand = "${desktop.shell}/bin/flatwork-shell";
                lockCommand = "${desktop.lock}/bin/flatwork-lock";
                startupCommand = "${pkgs.coreutils}/bin/true";
              };
            in pkgs.runCommand "quickshell-stock-niri-config-test" { nativeBuildInputs = [ pkgs.niri ]; } ''
              niri validate --config ${niriConfig}
              touch "$out"
            '';
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          docker = pkgs.mkShell {
            packages = with pkgs; [
              docker-compose
              lazydocker
            ];
            shellHook = ''
              echo "🐳 Docker Tools Loaded"
            '';
          };
        }
      );

      nixosConfigurations = {
        probookg8-quickshell = mkQuickshellHost "probookg8";
        surface3-quickshell = mkQuickshellHost "surface3";

        probookg8 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
            theme = inputs.flatwork-ui.lib.themes.default;
          };
          modules = [
            ./hosts/probookg8/configuration.nix
            inputs.agenix.nixosModules.default
            inputs.nix-index-database.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = {
                inherit inputs;
                theme = inputs.flatwork-ui.lib.themes.default;
              };
              home-manager.users.jurre = import ./home/default.nix;
            }
          ];
        };

        surface3 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
            inherit (inputs) linux-surface;
          };
          modules = [
            ./hosts/surface3/configuration.nix
          ];
        };
      };
    };
}
