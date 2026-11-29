{
  description = "Jurre's NixOS machines";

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
    # The whole desktop (session, shell, theming) comes from Flatwork UI.
    flatwork-ui = {
      url = "github:jurrebuunk/flatwork-ui";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    linux-surface = {
      # Pinned to match the kernelVersion/patchSeries baked into
      # hosts/surface3/core/surface-kernel.nix. Bump both together.
      url = "github:linux-surface/linux-surface/8c62d84193a38bd097238b192a4f7262db8a9f7e";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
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
        probookg8 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/probookg8/configuration.nix ];
        };

        surface3 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
            inherit (inputs) linux-surface;
          };
          modules = [ ./hosts/surface3/configuration.nix ];
        };
      };
    };
}
