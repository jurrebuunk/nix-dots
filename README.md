# ❄️ nix-dots

Personal NixOS / Home Manager configuration using flakes

## Overview

This repository contains my personal setup: a flake-based configuration for both system-level (NixOS) and user-level (Home Manager) settings.

It also defines Nixy's operating style for this laptop: a calm, Nix-native assistant that prefers declarative changes, terminal-first workflows, and reproducible fixes.

## Structure

| Path         | Content                               |
| ------------ | ------------------------------------- |
| `hosts/`     | Host-specific NixOS configuration     |
| `home/`      | Home Manager configuration for users  |
| `modules/`   | Shared modules (system, dev environments) |
| `flake.nix`  | Flake definition                      |
| `flake.lock` | Locks dependencies                    |
| `NIXY.md`    | Assistant persona and working style   |

## Hosts

| Hostname / flake target | Configuration | Rebuild |
| --- | --- | --- |
| `surface3` | `hosts/surface3/` | `sudo nixos-rebuild switch --flake .#surface3` |
| `probookg8` | `hosts/probookg8/` | `sudo nixos-rebuild switch --flake .#probookg8` |

Run rebuild commands from this repository on the corresponding machine.

### Host-local core modules

Each host imports its own `hosts/<hostname>/core/` directory. These are independent system configurations, not a shared baseline:

- `hosts/probookg8/core/`: boot/kernel, Intel hardware, hibernation, networking, audio workarounds, Bluetooth, users, applications, services, Nix settings, overlays, and Python tools.
- `hosts/surface3/core/`: boot/Surface kernel, hardware, power and sensor workarounds, networking, audio, Bluetooth, users/SSH, applications, services, and Nix settings.

`configuration.nix` selects the host's hardware, core, the desktop, optional development modules, and original state version.

### Desktop

The whole desktop comes from the [Flatwork UI](https://github.com/jurrebuunk/flatwork-ui) flake: greetd autologin into a gtklock-locked niri session, the Quickshell shell, and themed GTK, Firefox, Alacritty, Thunar, Fastfetch and Bash. See its README for options and shortcuts.

- `modules/desktop.nix`: enables it for `jurre` with the `hue-gradient-design` theme and adds the kanshi monitor profiles (`home/kanshi.nix`). Both hosts import it.
- Per host: the Firefox profile location, and on `probookg8` the Nemotron key (`flatwork.desktop.niri.extraBinds`) and personal Home Manager configuration (`home/`: applications, agents, Obsidian theme, nix-index).

Hardware workarounds and power policies stay in `hosts/`. To change the desktop itself, change Flatwork UI and run `nix flake update flatwork-ui`.

## Usage

1. Clone the repository:

   ```bash
   git clone https://github.com/jurrebuunk/nix-dots.git
   ```
2. Go into the directory and update the flake:

   ```bash
   cd nix-dots
   nix flake update
   ```
3. For a NixOS host, edit `hosts/<hostname>/configuration.nix` and run:

   ```bash
   sudo nixos-rebuild switch --flake .#<hostname>
   ```
Home Manager runs as part of the NixOS rebuild.

## Development Environments

This configuration uses a modular approach for development environments to keep the base system clean.

- **Structure**: Development tools are defined in `modules/development/`.
  - `default.nix`: Imports system-wide dev tools (like Docker).
  - `envs.nix`: Defines isolated environments (Python, Laravel, project-specific).
  - `docker.nix`: System-level Docker configuration.

- **Usage**: Use `nix develop` to enter specific shells defined in `flake.nix` (which pull from `envs.nix`).

  ```bash
  # Enter the Python environment
  nix develop .#python

  # Enter the Laravel environment
  nix develop .#laravel

  # Enter the Growpad project environment
  nix develop .#b302growpad
  ```

- **Project Shells**: Project-specific shells (like `b302growpad`) come with automated service management.
  - **Auto-start**: Services (Docker containers, dev servers) start automatically in background `screen` sessions upon entry.
  - **Commands**:
    - `*-start`: Start services (e.g. `growpad-start`).
    - `*-stop`: Stop services.
    - `*-restart`: Restart services.
    - `*-status`: Check if services are running.

## Secrets with agenix

This repo includes `agenix` for encrypted secrets:

- Recipient definitions live in `secrets/secrets.nix`
- Encrypted secret files live in `secrets/*.age`
- NixOS wiring is enabled in `flake.nix` and `hosts/probookg8/configuration.nix`

Common commands:

```bash
# Edit or create a secret (uses secrets/secrets.nix)
nix run github:ryantm/agenix -- -e secrets/proxmox-token-secret.age

# Rebuild and activate
sudo nixos-rebuild switch --flake .#probookg8
```

## Purpose

- Single source of truth for all system and user configurations
- Reusable modules to quickly set up new systems
- Clean, declarative configuration via flakes

## Notes

- This is a **personal configuration**: modifications are needed for your own use
- Some modules or settings may be hardware- or machine-dependent
- Use at your own risk — back up your system before applying changes

## Contributions & Ideas

While this is my personal setup, suggestions or discussions are welcome! Feel free to open an issue or pull request.
