{ ... }:

{
  imports = [
    ./hw-config.nix
    ./core
    ../../modules/desktop/niri-quickshell
  ];

  # Style the existing Firefox profile instead of creating an empty one.
  home-manager.users.jurre.programs.firefox = {
    configPath = ".config/mozilla/firefox";
    profiles.default.path = "frwh0qc3.default";
  };

  system.stateVersion = "26.05";
}
