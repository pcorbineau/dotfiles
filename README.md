# pcorbineau dotfiles

Monorepo for Windows + NixOS configuration, with a `core/` + `profiles/` layout.

- **Windows**: deployed by a stdlib-only Python applier (`scripts/apply.py`). No chezmoi, no PowerShell/batch scripts.
- **NixOS** (WSL now, bare metal later): declarative flake + home-manager, with the [Noctalia suite](https://docs.noctalia.dev) (Umbriel compositor, Noctalia shell, Luciole file manager, Noctalia Greeter) as the desktop base.
- **Neovim**: `pcorbineau/neovim` stays the upstream repo; cloned to `~/.config/nvim` on both OSes (Windows via the applier with `XDG_CONFIG_HOME=%USERPROFILE%\.config`; NixOS via home-manager activation).
- **Secrets** (SSH keys, tokens, cloud credentials) live in Proton Pass, never here.

## Layout

```
flake.nix                 nixosConfigurations: {wsl,desktop}-{personal,pro}
core/                     Shared configs
  git/gitconfig.common      shared git settings
  git/gitconfig.includeIf   includeIf for tpac work dirs
  shell/oh-my-posh/         oh-my-posh theme (fish + used as baseline)
  config/{lsd,lazygit,opencode,btop,noctalia,umbriel,luciole}/
profiles/
  personal/git.gitconfig    personal identity (paulcorbineau@gmail.com)
  pro/git.gitconfig         work identity (paul.corbineau@tpac-ndt.com)
windows/
  targets.toml              Windows deployment manifest
  git/gitconfig.windows     Windows-only git settings (longpaths)
  terminal/settings.json    Windows Terminal settings
  clink/clink_settings      Clink settings
scripts/apply.py            Windows applier (and capture/status)
nixos/
  hosts/{wsl,desktop}/      host-specific NixOS modules
  modules/                  base + Noctalia desktop + WSLg nested launcher
  home/                     home-manager modules (fish/OMP, git, nvim, CLI, Noctalia)
  profiles/{personal,pro}/  profile-specific NixOS/HM extensions
```

Profiles are layered on top of core:

- **Git identity** is just `profiles/<profile>/git.gitconfig`, read by both the Windows applier and NixOS home-manager. Work repos under `~/dev/tpac/` and `~/workspaces/tpac/` always get the pro identity via `includeIf`.
- **Adding pro-only settings later**:
  - NixOS: add modules/attrs in `nixos/profiles/pro/default.nix` (or sibling modules it imports), e.g. `home-manager.users.pcorbineau = { home.packages = [...]; home.sessionVariables = {...}; };`.
  - Windows: add `profiles/pro/env.toml` (string -> string user environment variables) and/or `profiles/pro/windows/targets.toml` with extra `[[junction]]`/`[[copy]]` entries.

## Windows

Requirements: Python 3.11+ (uses `tomllib`) and Git in `PATH`.

```powershell
cd C:\Users\pcorbineau\dotfiles

# Preview what would change
python .\scripts\apply.py apply --profile personal --dry-run

# Apply the personal profile
python .\scripts\apply.py apply --profile personal

# Switch to the pro profile (only git identity changes today)
python .\scripts\apply.py apply --profile pro

# Check sync state (exit code 1 if something differs)
python .\scripts\apply.py status --profile personal

# Pull Windows Terminal / Clink changes made through their UIs back into the repo
python .\scripts\apply.py capture
```

What `apply` does on Windows:

- Renders `~/.gitconfig` from `core/git/gitconfig.common` + `windows/git/gitconfig.windows` + `profiles/<profile>/git.gitconfig`, and writes `~/.config/git/tpac.gitconfig` for the work-dir `includeIf`.
- Creates NTFS directory junctions (no admin needed) for `~/.config/lsd`, `~/.config/lazygit`, `~/.config/btop` and copies `opencode.jsonc` into `~/.config/opencode/` (generated files like `node_modules` stay untouched).
- Copies Windows Terminal `settings.json` and Clink `clink_settings`. Existing files/directories that are not already managed are backed up as `*.bak-<timestamp>`.
- Clones `pcorbineau/neovim` into `~/.config/nvim` (or fast-forwards `git pull --ff-only` if already cloned) and sets the user env var `XDG_CONFIG_HOME=%USERPROFILE%\.config` so Neovim 0.13 uses `~/.config/nvim` just like on Linux. The old `%LOCALAPPDATA%\nvim` clone is left untouched and becomes unused; `%LOCALAPPDATA%\nvim-data` stays as is. Restart terminals after the first apply.
- Windows Terminal rewrites its `settings.json` when you use its UI; run `capture` to bring those changes back into the repo, then commit.

## NixOS

The flake outputs four configurations: `wsl-personal`, `wsl-pro`, `desktop-personal`, `desktop-pro`.

### WSL (NixOS 26.05 distro)

Clone the repo inside the NixOS distro (e.g. `/home/pcorbineau/dotfiles` or `/home/nixos/dotfiles` before the rename) and switch as root for the first rebuild because the default user changes from `nixos` to `pcorbineau`:

```sh
sudo nixos-rebuild switch --flake /path/to/dotfiles#wsl-personal
# or from Windows while the default user is still nixos:
# wsl -d NixOS -u root -- nixos-rebuild switch --flake /mnt/c/Users/pcorbineau/dotfiles#wsl-personal
```

Then terminate and reopen the distro:

```powershell
wsl --terminate NixOS
wsl -d NixOS
```

- User is now `pcorbineau` with fish + oh-my-posh, passwordless sudo on WSL.
- `~/.config/nvim` is cloned on first home-manager activation.
- The Noctalia suite is enabled on WSL too: there is no greeter/display manager. Inside a WSLg session (with `WAYLAND_DISPLAY` set), `wsl-desktop` starts Umbriel as a nested Wayland compositor; Noctalia autostarts inside it.
  - Current limitation (Umbriel 1.1.0 on WSLg): Umbriel's fx_renderer requires a DRM render node (`/dev/dri`), which WSLg does not expose, so `wsl-desktop` currently fails with `Cannot create GLES2 renderer: no DRM FD available`. All packages, configs and the launcher are installed and ready; the full desktop works on bare metal and will work here once WSLg provides a DRM/EGL render node (or Umbriel gains a non-DRM renderer).
- Switch profile with `sudo nixos-rebuild switch --flake /path/to/dotfiles#wsl-pro` (personal is the default).

### Bare metal (future)

1. Replace `nixos/hosts/desktop/hardware-configuration.nix` with the output of `nixos-generate-config --root /mnt` from the real install media.
2. Change the initial password (`changeme`) in `nixos/hosts/desktop/default.nix` (or set `hashedPasswordFile`).
3. Install/switch with `sudo nixos-rebuild switch --flake /path/to/dotfiles#desktop-personal` (or `desktop-pro`).
4. The Noctalia Greeter (greetd) is the only display manager; pick the Umbriel session at login. Noctalia's Wi-Fi/Bluetooth/battery features use NetworkManager, BlueZ, UPower and power-profiles-daemon, enabled in that host.

Noctalia-family flake inputs (`noctalia`, `umbriel`, `luciole`) use their `cachix` branches and intentionally do **not** follow the root `nixpkgs` so the binary cache (`https://noctalia.cachix.org`) hits. Keep it that way unless you are fine compiling locally.

### Notes

- `nixos/home/noctalia.nix` deploys the shared TOML baseline files from `core/config/{noctalia,umbriel,luciole}` through the Noctalia/Umbriel/Luciole home-manager modules.
- Noctalia runtime changes made in its Settings UI live in `~/.local/state/noctalia/settings.toml` and override declarative defaults; edit the repo files for baseline changes.
- `nixos/profiles/<profile>/default.nix` is intentionally almost empty today: drop pro/personal-only NixOS or home-manager settings there as needs grow.
