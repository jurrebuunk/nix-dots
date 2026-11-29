{ ... }:

{
  imports = [
    ./hw-config.nix
    ./core
    ../../modules/desktop/niri-quickshell
  ];
  system.stateVersion = "26.05";
}
