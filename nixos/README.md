# NixOS

![Noctalia desktop with fastfetch](../assets/nixos-desktop.png)

*Preview of the Noctalia desktop with fastfetch. WSLg can't run Umbriel yet; this is what bare metal will look like.*

The flake is at the repo root. Configurations: `.#wsl-personal`, `.#wsl-pro`, `.#desktop-personal`, `.#desktop-pro`.

## Rebuild

```sh
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#wsl-personal
```

Switch profiles with `.#wsl-pro`. Update inputs with `nix flake update` before rebuilding.

First rebuild on WSL (run as root once, since the default user changes from `nixos` to `pcorbineau`):

```powershell
wsl -d NixOS-Dotfiles -u root -- nixos-rebuild switch --flake /mnt/c/Users/pcorbineau/dotfiles#wsl-personal
wsl --terminate NixOS-Dotfiles
```

## Layout

- `nixos/hosts/wsl/` — NixOS-WSL, user `pcorbineau`, no greeter, base + desktop + `wsl-desktop`.
- `nixos/hosts/desktop/` — bare-metal skeleton. Replace `hardware-configuration.nix`, change `changeme`, then switch to `.#desktop-personal`. NetworkManager, Bluetooth, UPower, power-profiles-daemon and the Noctalia Greeter are enabled; keep the greeter as the only display manager.
- `nixos/modules/base.nix` - flakes, Noctalia Cachix cache, Nushell (fish as fallback), minimal tools.
- `nixos/modules/desktop-noctalia.nix` — Umbriel, Luciole, GVfs, portals, kitty, Monaspace Nerd Font.
- `nixos/home/` — home-manager modules:
  - `shell.nix`: Nushell + oh-my-posh (fish remains as fallback)
  - `git.nix`: `~/.gitconfig` from `core/git/` and `profiles/<profile>/git.gitconfig`
  - `neovim.nix`: neovim, `tree-sitter` CLI and gcc
  - `nvim.nix`: clones `pcorbineau/neovim` into `~/.config/nvim` (don't enable HM `programs.neovim`, it overwrites `init.lua`)
  - `cli.nix`: lsd, lazygit and shared CLI configs
  - `noctalia.nix`: Noctalia/Umbriel/Luciole settings from `core/config/`
  - `dev.nix`: direnv + nix-direnv
  - `secrets.nix`: Proton Pass CLI, key provider, SSH agent
- `nixos/profiles/<name>/default.nix` — profile-only NixOS/HM settings.

The Noctalia inputs use their `cachix` branches and don't follow the root nixpkgs, so prebuilt binaries are used. Leave that alone unless you want to compile C++.

## WSL notes

- `wsl-desktop` starts Umbriel nested under WSLg. WSLg has no DRM render node, so Umbriel's renderer currently fails; the desktop packages are installed and ready for bare metal.
- If `nixos-rebuild` warns that activation for root failed (no D-Bus), the switch still applied. Running it from the normal user shell again is fine.
- Terminate and reopen WSL if user units don't pick up a change.

## Neovim treesitter

Neovim 0.12+ uses the `tree-sitter` CLI flow. `pcorbineau/neovim` calls `require('nvim-treesitter').install('all', { max_jobs = 4 })` on startup, so missing parsers are installed automatically; `:TSUpdate` updates existing ones. First start downloads and compiles a lot of grammars (`:TSLog` shows progress).

## Project shells (direnv)

`direnv` + `nix-direnv` are enabled. `~/dev/sandbox` is the Conan example: it has `flake.nix` + `.envrc` (`use flake`). On enter, `cmake`, `ninja`, `gcc`, `pkg-config`, `conan`, `clang-tools` and `gersemi` are loaded. After changing `flake.nix`, run `direnv reload`.

The sandbox uses `conanfile.txt` with `catch2/3.16.1`. The Conan profile (`~/.conan2/profiles/default`) sets Ninja and `[platform_tool_requires] cmake/4.5.0` so Conan uses Nix's CMake instead of a generic binary. Bump that version if nixpkgs' CMake changes.

```sh
conan install . --build=missing
cmake --preset conan-release
cmake --build --preset conan-release
```

## Proton Pass

`pass-cli login` once (open the printed URL in your browser). The key provider is `fs`, so the login survives WSL restarts. SSH keys in Proton Pass are served by `proton-pass-ssh-agent.service`; `SSH_AUTH_SOCK` is exported in Nushell and fish. Check with:

```sh
systemctl --user status proton-pass-ssh-agent
ssh-add -l
ssh -T git@github.com
```

If the local DB gets out of sync, run `pass-cli logout --force`, make sure `~/.local/share/proton-pass-cli/.session` exists, then log in again. Inject secrets with `pass-cli run --env-file <template.env> -- <command>`; templates only contain `pass://vault/item/field` references. No secret values in this repo or the Nix store.
