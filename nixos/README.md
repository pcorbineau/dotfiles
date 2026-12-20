# NixOS (WSL + bare metal)

The flake lives at the **repo root** (`flake.nix`), so the shared `core/` and `profiles/` files are part of the flake source. On NixOS the repo is cloned at `/home/pcorbineau/dotfiles`.

```sh
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#wsl-personal    # or .#wsl-pro
nix flake update && sudo nixos-rebuild switch --flake .#wsl-personal
```

Outputs: `wsl-personal`, `wsl-pro`, `desktop-personal`, `desktop-pro`. `flake.lock` pins inputs; Noctalia-family inputs (`noctalia`, `umbriel`, `luciole`) use their `cachix` branches and deliberately do not follow the root nixpkgs so the binary cache hits.

## Architecture

```
flake.nix
  └─ mkHost <host> <profile>
       ├─ specialArgs: inputs, hostName, profileName
       ├─ host module        nixos/hosts/<host>/default.nix
       ├─ profile module     nixos/profiles/<profile>/default.nix
       ├─ nixos/modules/*    system-wide settings
       └─ home-manager       nixos/home/* + home-manager.users.pcorbineau
```

- **`nixos/hosts/wsl/`** — NixOS-WSL module, default user `pcorbineau`, passwordless sudo for wheel, base + Noctalia desktop + `wsl-desktop`; no display manager/greeter.
- **`nixos/hosts/desktop/`** — bare-metal skeleton: imports `hardware-configuration.nix` (placeholder, replace with `nixos-generate-config` output), base + Noctalia desktop, initial password `changeme` to change, NetworkManager/Bluetooth/UPower/power-profiles-daemon, and `services.displayManager.noctalia-greeter` (the only display manager).
- **`nixos/modules/base.nix`** — flakes + `https://noctalia.cachix.org`, timezone, user `pcorbineau` (`fish`), minimal packages (`git`, `neovim`, `ripgrep`, `fd`, `python3`, `delta`).
- **`nixos/modules/desktop-noctalia.nix`** — system half of the Noctalia suite: `programs.umbriel` (compositor + session + portal), `programs.luciole`, GVfs, XDG portals + GTK fallback, kitty, wl-clipboard, Monaspace Nerd Font.
- **`nixos/modules/wsl-desktop.nix`** — installs the `wsl-desktop` wrapper (nested Umbriel under WSLg; fixes `WAYLAND_DISPLAY` socket path). WSLg currently lacks a DRM render node so Umbriel's GLES2 renderer cannot start there; the full desktop is ready for bare metal.

### Home modules (`nixos/home/`)

| Module | Purpose |
|---|---|
| `shell.nix` | fish + oh-my-posh theme from `core/shell/oh-my-posh/` |
| `git.nix` | `~/.gitconfig` generated from `core/git/*` + `profiles/<profileName>/git.gitconfig`; `~/.config/git/tpac.gitconfig` for work-dir includeIf |
| `neovim.nix` | installs `neovim`, `tree-sitter` CLI, `gcc`; sets `EDITOR`/`VISUAL` and fish `vi`/`vim` aliases |
| `nvim.nix` | activation clones `pcorbineau/neovim` into `~/.config/nvim` (mutable clone; `git -C ~/.config/nvim pull` to update). Do not enable HM `programs.neovim`, it would overwrite `init.lua` |
| `cli.nix` | installs `lsd` + `lazygit`; deploys configs for lsd/lazygit/opencode/btop |
| `noctalia.nix` | Noctalia/Umbriel/Luciole home modules with shared TOML baselines from `core/config/` |
| `dev.nix` | `direnv` + `nix-direnv` with fish hook |
| `secrets.nix` | `proton-pass-cli` + `openssh`, `PROTON_PASS_KEY_PROVIDER=fs`, `SSH_AUTH_SOCK`, systemd user `proton-pass-ssh-agent` service |

`nixos/profiles/<name>/default.nix` are extension hooks for profile-only NixOS/home-manager settings; `profiles/<name>/git.gitconfig` is shared with Windows. Work repos under `~/dev/tpac/` and `~/workspaces/tpac/` automatically use the pro identity.

## Neovim treesitter (Neovim 0.12+)

`pcorbineau/neovim` uses the `nvim-treesitter` main branch, which installs parsers via the standalone `tree-sitter` CLI (>= 0.26.1), `tar`/`curl`, and a C compiler. `neovim.nix` provides `tree-sitter` 0.27.x and `gcc`; `lua/plugins/treesitter.lua` calls `require('nvim-treesitter').install('all', { max_jobs = 4 })` on startup, installing all missing parsers (no-op for installed ones); `:TSUpdate` updates existing ones. First start on WSL downloads/compiles many grammars asynchronously (`:TSLog`, `:checkhealth nvim-treesitter`).

## Per-project dev shells (direnv)

`~/dev/sandbox` is the example: it has `flake.nix` (pinned to the same nixpkgs revision as the dotfiles flake) + `.envrc` (`use flake`), and was allowed once with `direnv allow`. Entering the directory auto-loads its tools. After editing `flake.nix`: `direnv reload` (or re-enter the directory). Update inputs with `nix flake update` then `direnv reload`.

The sandbox is a Conan project: devShell contains `cmake`, `ninja`, `gcc`, `pkg-config`, `conan`, `clang-tools`, `gersemi`. Conan profile `~/.conan2/profiles/default` uses `tools.cmake.cmaketoolchain:generator=Ninja` and `[platform_tool_requires] cmake/4.5.0` so Conan uses Nix's CMake instead of a generic Linux binary. `conanfile.txt` requires `catch2/3.16.1`. Typical flow: `conan install . --build=missing`, `cmake --preset conan-release`, `cmake --build --preset conan-release`. If nixpkgs' CMake version changes, update `platform_tool_requires` in the Conan profile.

## Proton Pass secrets

- `pass-cli` is installed via `secrets.nix`; login with `pass-cli login` (browser URL; open in Windows browser).
- `PROTON_PASS_KEY_PROVIDER=fs` keeps the local encryption key in a `0600` file in `~/.local/share/proton-pass-cli/.session/` so login survives WSL restarts. If the DB/key ever gets out of sync after changing providers: `pass-cli logout --force`, ensure `~/.local/share/proton-pass-cli/.session` exists, then log in again.
- SSH keys stored in Proton Pass are served by `proton-pass-ssh-agent.service`; `SSH_AUTH_SOCK=/home/pcorbineau/.ssh/proton-pass-agent.sock` is exported in fish via home-manager. Check with `systemctl --user status proton-pass-ssh-agent`, `ssh-add -l`, `ssh -T git@github.com`.
- Inject secrets into processes with `pass-cli run --env-file .env -- <command>` where `.env` contains `pass://vault/item/field` references; templates use `pass-cli inject`. Never store secret values in this repo or the Nix store.

## WSL notes

- First-time rebuild from the old default user: `wsl -d NixOS-Dotfiles -u root -- nixos-rebuild switch --flake /mnt/c/Users/pcorbineau/dotfiles#wsl-personal`, then `wsl --terminate NixOS-Dotfiles` and reopen (default user becomes `pcorbineau`).
- If `nixos-rebuild` reports `user activation for root failed` (no root D-Bus in WSL), the activation still completes; re-run from the `pcorbineau` user session if needed.
- Terminate/reopen WSL if a systemd user unit does not pick up changes: `wsl --terminate NixOS-Dotfiles`.
- The repo in `/home/pcorbineau/dotfiles` is a git clone; sync changes from the Windows copy by copying or committing/pushing.
