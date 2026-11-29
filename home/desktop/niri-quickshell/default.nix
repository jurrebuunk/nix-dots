{ config, lib, pkgs, inputs, theme, ... }:

let
  desktop = import ../../../modules/desktop/niri-quickshell/package.nix { inherit pkgs theme; };
  c = theme.colors;
  startup = pkgs.writeShellApplication {
    name = "flatwork-desktop-start";
    runtimeInputs = [ pkgs.niri pkgs.systemd pkgs.dbus desktop.lock ];
    text = ''
      export XDG_CURRENT_DESKTOP=niri
      export XDG_SESSION_TYPE=wayland
      dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE NIRI_SOCKET
      # Do not start the desktop UI unless gtklock confirms the compositor
      # has acquired the session lock. A failure ends the autologin session.
      if ! flatwork-lock; then
        niri msg action quit --skip-confirmation || true
        exit 1
      fi
      systemctl --user start swayidle.service quickshell-desktop.service
    '';
  };
in
{
  imports = [
    inputs.flatwork-ui.homeManagerModules.gtk
    inputs.flatwork-ui.homeManagerModules.alacritty
    inputs.flatwork-ui.homeManagerModules.bash-prompt
  ];

  home.stateVersion = lib.mkDefault "24.05";
  programs.bash.enable = true;
  home.packages = [
    desktop.shell desktop.lock desktop.helper
    pkgs.alacritty pkgs.thunar pkgs.xwayland-satellite
    pkgs.networkmanagerapplet pkgs.blueman pkgs.playerctl
    pkgs.grim pkgs.slurp pkgs.wl-clipboard
  ];
  # Qt's GTK platform integration reads the same GTK font and Qogir icons.
  home.sessionVariables.QT_QPA_PLATFORMTHEME = "gtk3";

  xdg.configFile."niri-quickshell/config.kdl".source = pkgs.callPackage ./niri-config.nix {
    inherit theme;
    shellCommand = "${desktop.shell}/bin/flatwork-shell";
    lockCommand = "${desktop.lock}/bin/flatwork-lock";
    startupCommand = "${startup}/bin/flatwork-desktop-start";
  };
  xdg.configFile."gtklock/config.ini".text = ''
    [main]
    time-format=%H:%M
    date-format=%A, %d %B %Y
  '';
  xdg.configFile."gtklock/style.css".text = ''
    window {
      background-image: url("${theme.wallpaper}");
      background-size: cover;
      background-position: center;
      background-color: ${c.background};
      color: ${c.text};
      font-family: "${theme.fonts.serif}";
      font-size: ${toString theme.fonts.sizes.serifUi}pt;
    }
    #window-box {
      background: ${c.background};
      border: 1px solid ${c.border};
      border-radius: 0;
      padding: 24px;
    }
    entry, button {
      background: ${c.background};
      color: ${c.text};
      border: 1px solid ${c.border};
      border-radius: 0;
      box-shadow: none;
    }
    entry:focus, button:focus { border-color: ${c.accentBright}; }
    button:hover { background: ${c.surface}; }
    #error-label { color: ${c.error}; }
    #clock-label { font-family: "${theme.fonts.mono}"; }
    #date-label { color: ${c.textMuted}; font-style: italic; }
  '';

  systemd.user.services.quickshell-desktop = {
    Unit = {
      Description = "Flatwork desktop shell (Quickshell)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${desktop.shell}/bin/flatwork-shell";
      Restart = "on-failure";
      RestartSec = 2;
      Environment = "PATH=${lib.makeBinPath [ pkgs.niri pkgs.systemd pkgs.bash pkgs.networkmanagerapplet pkgs.blueman ]}";
    };
    # Started by the lock-confirmed startup gate, never by autologin directly.
  };
  services.swayidle = {
    enable = true;
    extraArgs = [ "-w" ];
    events = {
      before-sleep = "${desktop.lock}/bin/flatwork-lock";
      after-resume = "${desktop.lock}/bin/flatwork-lock";
      lock = "${desktop.lock}/bin/flatwork-lock";
    };
    timeouts = [{ timeout = 300; command = "${desktop.lock}/bin/flatwork-lock"; }];
  };
  systemd.user.services.swayidle.Install.WantedBy = lib.mkForce [ ];
}
