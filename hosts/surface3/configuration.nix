{ ... }:

{
  imports = [
    ./hw-config.nix
    ./core
    ../../modules/desktop.nix
  ];

  # Style the existing Firefox profile instead of creating an empty one.
  home-manager.users.jurre.programs.firefox.profiles.default.path = "frwh0qc3.default";

  # Keep this at the initial installation release, even after upgrades.
  system.stateVersion = "26.05";
}
