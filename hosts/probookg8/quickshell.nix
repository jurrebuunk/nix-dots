{ inputs, ... }:

{
  imports = [
    ./hw-config.nix
    ./core
    inputs.agenix.nixosModules.default
    inputs.nix-index-database.nixosModules.default
    ../../modules/development
    ../../modules/desktop/niri-quickshell
  ];
  system.stateVersion = "25.05";
}
