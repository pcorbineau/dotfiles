# dotfiles

My Windows and NixOS setup in one repo. Windows is managed with a few Python scripts; NixOS uses a flake with home-manager and the Noctalia desktop (Umbriel, Noctalia, Luciole, Greeter).

| Windows | NixOS |
| --- | --- |
| ![Windows Terminal: cmd + Clink + Oh My Posh](assets/windows-terminal.png) | ![Noctalia desktop with fastfetch](assets/nixos-desktop.png) |

There are two profiles: `personal` and `pro` (work email `paul.corbineau@tpac-ndt.com`). Shared config is in `core/`; profile-only files live in `profiles/<name>/` (currently `git.gitconfig`). Repos under `~/dev/tpac/` and `~/workspaces/tpac/` pick the work email automatically through `includeIf`.

## Layout

```
flake.nix               # NixOS outputs: {wsl,desktop}-{personal,pro}
core/                   # shared configs (git, oh-my-posh, lsd, lazygit, opencode, btop, noctalia/umbriel/luciole)
profiles/               # personal + pro fragments
windows/                # Windows configs, targets.toml, packages.toml, README
scripts/
  apply.py              # Windows dotfiles: apply / status / capture
  windows_packages.py   # pinned Windows packages: apply / status (winget + choco fallback)
nixos/                  # flake modules, hosts, home-manager, README
assets/                 # README previews
```

## Windows

```powershell
cd C:\Users\pcorbineau\dotfiles
python .\scripts\apply.py apply --profile personal
python .\scripts\windows_packages.py status
python .\scripts\windows_packages.py apply --dry-run
```

More in [windows/README.md](windows/README.md).

## NixOS

```sh
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#wsl-personal
```

More in [nixos/README.md](nixos/README.md).

## Secrets

Everything sensitive lives in Proton Pass: SSH keys, GitHub/GitLab tokens, registry and cloud credentials, AI API keys. This repo only contains `pass://vault/item/field` references, and `pass-cli` injects them when needed (`pass-cli run`, `pass-cli inject`, SSH agent). Keep secrets out of `profiles/*/env.toml`, the Nix store and shell rc files.
