# The Flatwork desktop for jurre. Everything desktop-related comes from the
# flatwork-ui flake; hosts only add machine-specific settings.
{ inputs, ... }:

{
  imports = [ inputs.flatwork-ui.nixosModules.desktop ];

  flatwork.desktop = {
    enable = true;
    user = "jurre";
  };
  flatwork.theme = "hue-gradient-design";

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users.jurre.imports = [ ../home/kanshi.nix ];
  };
}
