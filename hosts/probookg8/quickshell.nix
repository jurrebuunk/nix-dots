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
  # Same Firefox profile location as the original ProBook home configuration.
  home-manager.users.jurre.programs.firefox.configPath = ".mozilla/firefox";

  system.stateVersion = "25.05";
}
