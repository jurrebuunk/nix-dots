# Niri + Quickshell desktop

An independent third desktop implementation. It does not import the existing
`modules/desktop/niri` module, its compositor patch, or Flatwork UI's bundled
Waybar/Rofi/Mako/SwayOSD desktop module. The original host targets are unchanged.

## Profiles and activation

| Flake target | Hardware/core configuration | Desktop |
| --- | --- | --- |
| `surface3` | Surface Laptop 3 | Existing GNOME |
| `probookg8` | ProBook | Existing patched Niri |
| `surface3-quickshell` | Same Surface core, kernel and RAM exclusion | Stock Niri + Quickshell |
| `probookg8-quickshell` | Same ProBook core | Stock Niri + Quickshell |

Nothing is activated by adding these files. To stage a profile on its machine:

```sh
sudo nixos-rebuild boot --flake .#surface3-quickshell
# or, on the ProBook:
sudo nixos-rebuild boot --flake .#probookg8-quickshell
```

Reboot after a successful build. Keep the previous generation available in the
boot menu. Do not use `switch` from an active desktop unless you intend to replace
its display manager immediately. To revert, boot the previous generation or stage
the original `surface3` / `probookg8` target again.

The Niri and Quickshell derivations are the unmodified Nixpkgs packages. Normal
binary-cache availability still determines whether Nix downloads or builds them;
there is no promise that every dependency is always cached. Only QML, scripts and
configuration are authored here. No new Surface kernel is required.

## Login and locking

- greetd starts the Unix account `jurre` on initial login and after session exit.
- The session uses its own `~/.config/niri-quickshell/config.kdl`.
- One startup gate imports the Wayland/Niri environment and calls `flatwork-lock`.
- gtklock's daemon handshake waits for the compositor's **locked** event. Only
  after success does startup launch Quickshell and swayidle. Lock failure quits
  the compositor instead of starting an unlocked desktop.
- The lock mutex is scoped to the Wayland display and inherited by the gtklock
  daemon, so concurrent idle/logind/manual requests do not create duplicate
  lockers or let a different session bypass its startup lock.
- Idle locking happens after 300 seconds. `swayidle -w` handles logind lock,
  before-sleep and after-resume events. Manual locking is `Super+Shift+L`.
- PAM is generated through `security.pam.services.gtklock`, including GNOME
  keyring integration; no activation script writes `/etc/pam.d` manually.

Autologin plus a session locker is **not** disk encryption or a password-gated
login session. Authentication/unlock and actual suspend/resume must be tested on
the intended machine before relying on this configuration unattended.

## Shell responsibilities

Quickshell owns the wallpaper, bottom workspace/status bar, application/run
launcher, notifications and history, tray menus, volume/brightness OSD, desktop
controls, power confirmations and Polkit authentication dialog.

The interface includes live CPU temperature, RAM, display brightness, PipeWire
audio, battery, wireless signal and an ISO-week clock. Missing hardware is hidden
or marked unavailable. Niri events update workspace state and clicks focus the
appropriate output and workspace. Telemetry is read by one small Python process
every two seconds; it does not own any UI or notifications.

System actions use argument lists, not shell interpolation. Only the explicit
**run-command launcher** accepts a user-supplied shell command. Notification text
is plain text; notification actions use Quickshell's notification API. History
is in memory (50 entries), not advertised as persistent, and clears on restart.
Critical notifications do not expire automatically.

The controls panel switches saved NetworkManager connections, toggles Wi-Fi and
Bluetooth, and connects/disconnects paired devices. Advanced connection editing
and first-time Bluetooth pairing open `nm-connection-editor` and
`blueman-manager`; these are ordinary applications, not additional shell daemons.
A keyring, NetworkManager, PipeWire, UPower, portals and a Bluetooth service remain
necessary background infrastructure. gtklock and swayidle are intentional
exceptions to the single-Quickshell UI process.

### Shortcuts

| Key | Action |
| --- | --- |
| `Super+Return` | Alacritty |
| `Super+Space` | Application launcher |
| `Super+Alt+Space` | Run-command launcher |
| `Super+,` | Desktop controls |
| `Super+N` | Notification history / pause popups |
| `Super+Shift+L` | gtklock |
| `Super+H/J/K/L` | Existing Niri navigation |
| `Super+Ctrl+H/J/K/L` | Move columns/windows |
| `Super+1…0` | Workspace 1…10 |
| `Super+Ctrl+1…0` | Move column to workspace |
| Volume / brightness keys | Native Quickshell controls and OSD |
| Print / Ctrl+Print / Alt+Print | Niri screenshot tools |

Fork-only shake-to-enlarge/magnifier settings and shortcuts are deliberately not
present. The standard Niri configuration is validated with the standard binary.

## Flatwork styling and visual contract

The authoritative visual references are the user's existing desktop screenshot,
the repository's `DESIGN.MD`, and the pinned Flatwork UI modules/tokens. This is a
port of the established appearance, not a redesign.

- **Thesis:** preserve the current compact desktop while consolidating shell UI.
- **Own world:** opaque `#1b1818` surfaces, square corners, one-pixel gray structure,
  background-colored outer frames, muted blue selections, no decorative blur.
- **Story:** unlock as Jurre, launch and navigate applications, inspect status and
  receive actionable notifications without switching shell implementations.
- **First viewport:** the same Starship wallpaper; a 380px top-left launcher 16px
  from the edges; top-center 280px OSD; 300px top-right notifications; a centered
  bottom bar with ten-percent side insets. Controls retain this same visual system.
- **Form:** existing screenshot composition, explicitly pinned by the user; no
  alternate visual direction or concept seed. Preview telemetry is clearly
  isolated behind `FLATWORK_SHELL_PREVIEW=1`, never used in production.
- **Finish:** stock-Niri/config and backend checks, isolated Wayland render at
  1920×1080 and 1280×800, and an explicit list of untested machine-level behavior.

GTK styling is imported **directly** from
`inputs.flatwork-ui.homeManagerModules.gtk`; terminal styling comes from its
Alacritty module. This preserves STIX Two Text, IBM Plex Mono, Qogir-Dark icons,
McMojave cursors, GTK CSS and the original wallpaper. Quickshell's `Theme.qml` is
generated from that same theme object, not a copied palette. `ShellFrame` is named
distinctly from Qt Quick Controls' `Frame` to avoid a transparent fallback style.
The terminal cursor/GTK cursor settings are preserved, but the compositor patch's
cursor-enlargement feature is not included.

The shell package's `launcherOrder` argument controls the preferred applications
shown before the alphabetical remainder. Only installed desktop entries appear.

## Files and migration boundary

- `default.nix`: NixOS services, locked greetd autologin, PAM and Home Manager wiring.
- `package.nix`: stock-package wrappers, gtklock gate and generated theme/QML tree.
- `quickshell/`: all shell UI and Quickshell service integrations.
- `backend.py`: read-only telemetry and narrowly scoped system actions.
- `../../../home/desktop/niri-quickshell/`: portable user configuration and stock KDL.
- `../../../hosts/*/quickshell.nix`: machine-specific profile selection only.

The flake exports `nixosModules.niri-quickshell`,
`homeManagerModules.niri-quickshell` and `packages.<system>.quickshell-desktop`.
The NixOS module exposes `local.desktop.niriQuickshell.user` (default `jurre`) and
`.theme` (default Flatwork theme).

For the later Flatwork UI migration, move the package, QML, helper and portable
Home Manager/NixOS modules together. Replace the self-referential
`inputs.flatwork-ui` imports with that flake's own module/theme exports. Keep host
hardware, RAM reservations, kernels, users/passwords and secrets in this repo.

## Validation

```sh
nix build .#quickshell-desktop \
  .#checks.x86_64-linux.quickshell-backend \
  .#checks.x86_64-linux.quickshell-niri-config
nix eval .#nixosConfigurations.surface3-quickshell.config.system.build.toplevel.drvPath
nix eval .#nixosConfigurations.probookg8-quickshell.config.system.build.toplevel.drvPath
```

Verified locally on x86_64 Linux:

- `nix flake check --no-build` evaluates all four host profiles successfully.
- All 11 telemetry/action unit tests pass, and stock Niri validates the generated KDL.
- The shell package builds from the cached standard compositor/Quickshell packages.
- Isolated Wayland previews render at 1920×1080 and 1280×800, including the controls panel.
- Live D-Bus tests confirm normal notification expiration and critical-notification persistence.
- gtklock acquires an isolated compositor lock successfully; a repeated request is serialized, and the daemon retains its display-specific mutex.

Not yet tested: full host activation, actual password/PAM unlock, suspend/resume,
physical media keys, saved-network actions or multi-monitor hotplug on either
machine. Keep a previous generation for the first boot. The pinned upstream GTK
CSS emits an existing warning about `display`; the original Rofi profile emits
an existing renamed-option warning. Neither upstream module was modified here.

A full desktop run takes ownership of notification and Polkit services. Do not
launch it directly inside the existing desktop just to preview it. Use a separate
Wayland compositor **and D-Bus session**, with `FLATWORK_SHELL_PREVIEW=1` to disable
system actions, the live Niri stream and Polkit registration. Synthetic preview
telemetry and notifications are only a rendering fixture. Local review images
are under the ignored `.impeccable/review/` directory.
