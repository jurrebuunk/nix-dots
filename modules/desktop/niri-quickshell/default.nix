{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.local.desktop.niriQuickshell;
  session = pkgs.writeShellApplication {
    name = "niri-quickshell-session";
    runtimeInputs = [ pkgs.niri ];
    text = ''
      export XDG_CURRENT_DESKTOP=niri
      export XDG_SESSION_TYPE=wayland
      # niri-session imports this environment (including NIRI_CONFIG) and runs
      # niri.service, which activates graphical-session.target. Without it the
      # portals, kanshi and other session units refuse to start.
      export NIRI_CONFIG="$HOME/.config/niri-quickshell/config.kdl"
      exec niri-session
    '';
  };
in
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.flatwork-ui.nixosModules.fonts
  ];

  options.local.desktop.niriQuickshell = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "jurre";
      description = "Existing Unix account used by the locked autologin session.";
    };
    theme = lib.mkOption {
      type = lib.types.attrs;
      default = inputs.flatwork-ui.lib.themes.default;
      description = "Flatwork UI tokens shared by GTK, Niri and Quickshell.";
    };
  };

  config = {
    assertions = [{
      assertion = config.users.users.${cfg.user}.isNormalUser;
      message = "The Niri/Quickshell autologin account must be an existing normal user.";
    }];
    system.nixos.tags = [ "niri-quickshell" ];

    # Deliberately do NOT import ../niri or its shake-magnifier overlay.
    programs.niri = { enable = true; package = pkgs.niri; useNautilus = false; };
    programs.dconf.enable = true;
    security.polkit.enable = true;
    security.pam.services.gtklock.enableGnomeKeyring = true;
    services.gnome.gnome-keyring.enable = true;
    services.upower.enable = true;
    # The shell is the only desktop UI; don't launch XDG applets before locking.
    services.xserver.desktopManager.runXdgAutostartIfNone = false;
    services.udev.packages = [ pkgs.brightnessctl ];
    users.users.${cfg.user}.extraGroups = [ "video" ];
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    # Thunar with the same plugins, thumbnails, mounts and xfconf settings
    # storage as the original Niri desktop.
    programs.thunar = {
      enable = true;
      plugins = with pkgs; [ thunar-archive-plugin thunar-volman ];
    };
    programs.xfconf.enable = true;
    services.gvfs.enable = true;
    services.tumbler.enable = true;

    # Both initial boot and a compositor restart return to the locked session.
    # gtklock authenticates cfg.user through declarative NixOS PAM configuration.
    services.greetd = {
      enable = true;
      settings = {
        initial_session = { command = "${session}/bin/niri-quickshell-session"; user = cfg.user; };
        default_session = { command = "${session}/bin/niri-quickshell-session"; user = cfg.user; };
      };
    };
    environment.systemPackages = [ session pkgs.gtklock pkgs.brightnessctl ];
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "quickshell-backup";
      extraSpecialArgs = { inherit inputs; theme = cfg.theme; };
      users.${cfg.user} = {
        imports = [ ../../../home/desktop/niri-quickshell ];
        home.username = cfg.user;
        home.homeDirectory = config.users.users.${cfg.user}.home;
      };
    };
  };
}
