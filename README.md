# pcorbineau dotfiles

Monorepo for Windows and NixOS (WSL today, bare metal later).

- **Windows**: Python scripts for dotfiles and pinned Winget packages (Chocolatey fallback).
- **NixOS**: Flake + home-manager with the Noctalia suite, fish + oh-my-posh, direnv, and Proton Pass CLI.
- **Secrets**: Proton Pass only. The repo stores `pass://vault/item/field` references, never values.
- **Profiles**: `core/` + `profiles/personal/` or `profiles/pro/` (git identity and future profile-only settings).

## Secrets in Proton Pass

Store in Proton Pass (never in this repo, Nix store, shell rc files, or HKCU env):

- **SSH keys** (`SSH Key` items) for auth/signing — served by `pass-cli ssh-agent`.
- **Tokens/PATs**: GitHub, GitLab, npm/PyPI/registry, AI provider keys (e.g. opencode), AWS/Azure credentials, Docker registry tokens.
- Keep **Personal** and **Work-TPAC** in separate vaults; use one item per service and custom field names matching the env var (`GITHUB_TOKEN`, `GITLAB_TOKEN`, ...).
- Commit only reference templates like `GITHUB_TOKEN=pass://Personal/GitHub - Personal/GITHUB_TOKEN`; inject with `pass-cli run --env-file <tpl> -- <cmd>` (or `pass-cli inject` for config files).
- Non-secrets (user/email, hostnames, regions, tenant/client IDs) are fine in git.

## Layout

```
flake.nix                 # nixosConfigurations: {wsl,desktop}-{personal,pro}
core/                     # shared configs (git, oh-my-posh, lsd, lazygit, opencode, btop, noctalia/umbriel/luciole)
profiles/                 # personal + pro shared fragments (git.gitconfig)
windows/                  # Windows manifest + configs + docs
  packages.toml           # pinned Windows packages (winget + Chocolatey fallback)
  README.md
scripts/
  apply.py                # Windows dotfiles applier (apply / status / capture)
  windows_packages.py     # Windows pinned package install/update (apply / status)
nixos/
  hosts/{wsl,desktop}/    # host modules
  modules/                # system modules (base, Noctalia desktop, WSLg launcher)
  home/                   # home-manager modules (shell, git, nvim, neovim, cli, noctalia, dev, secrets)
  profiles/               # profile-specific NixOS/HM extension hooks
  README.md
```

## Quick start

**Windows**

```powershell
cd C:\Users\pcorbineau\dotfiles
python .\scripts\apply.py apply --profile personal
python .\scripts\windows_packages.py status
python .\scripts\windows_packages.py apply --dry-run
```

Details: [windows/README.md](windows/README.md)

**NixOS (WSL distro `NixOS-Dotfiles`)**

```sh
cd ~/dotfiles
sudo nixos-rebuild switch --flake .#wsl-personal
```

Details: [nixos/README.md](nixos/README.md)

## Updating profiles

- **Git identity**: edit `profiles/<name>/git.gitconfig` (shared by Windows and NixOS).
  Work repos under `~/dev/tpac/` and `~/workspaces/tpac/` automatically use the pro identity.
- **Windows profile extras**: add `profiles/<name>/env.toml` and/or `profiles/<name>/windows/targets.toml`.
- **NixOS profile extras**: add NixOS/home-manager settings in `nixos/profiles/<name>/default.nix`.
- Switch NixOS profile: `sudo nixos-rebuild switch --flake .#wsl-pro` (or `wsl-personal`).
