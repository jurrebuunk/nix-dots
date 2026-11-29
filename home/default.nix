# Personal Home Manager configuration on top of the Flatwork desktop, which
# already sets up the user, the desktop and the themed applications.
{ inputs, ... }:

{
  imports =
    [
      inputs.nix-index-database.homeModules.default
      ./apps
      #./moonlight.nix
    ];

  home.stateVersion = "24.05";

  # This machine's Firefox profile predates the XDG location.
  programs.firefox.configPath = ".mozilla/firefox";
}
