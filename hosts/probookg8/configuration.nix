{ inputs, ... }:

{
  imports = [
    ./hw-config.nix
    ./core
    inputs.agenix.nixosModules.default
    inputs.nix-index-database.nixosModules.default
    ../../modules/development
    ../../modules/desktop.nix
  ];

  # Personal applications and agents on top of the Flatwork desktop.
  home-manager.users.jurre.imports = [ ../../home ];

  # Was Hermes. Opens Nemotron input; tap opens/focuses, hold starts listening via key-repeat.
  flatwork.desktop.niri.extraBinds = ''
    XF86Launch8 cooldown-ms=250 { spawn "/home/jurre/nemotron-asr-typing-demo/scripts/run-gtk-keybind.sh"; }
  '';

  # Keep this at the initial installation release, even after upgrades.
  system.stateVersion = "25.05";
}
