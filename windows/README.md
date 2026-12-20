# Windows

![Windows Terminal: cmd.exe + Clink + Oh My Posh with fastfetch and lazygit](../assets/windows-terminal.png)

*Preview of the Windows Terminal setup: cmd.exe with Clink + Oh My Posh on the left, lazygit on the right.*

## Dotfiles

Needs Python 3.11+ and Git.

```powershell
cd C:\Users\pcorbineau\dotfiles
python .\scripts\apply.py apply --profile personal --dry-run
python .\scripts\apply.py apply --profile personal
python .\scripts\apply.py status --profile personal
```

Use `--profile pro` for the work Git identity. `apply.py`:

- generates `~/.gitconfig` from `core/git/` + `profiles/<profile>/git.gitconfig` and writes `~/.config/git/tpac.gitconfig` for work folders;
- junctions `~/.config/lsd`, `~/.config/lazygit` and `~/.config/btop` into the repo;
- copies `opencode.jsonc`, Windows Terminal settings and Clink settings;
- clones or fast-forwards `pcorbineau/neovim` into `~/.config/nvim` and sets `XDG_CONFIG_HOME=%USERPROFILE%\.config`;
- sets optional user env vars from `profiles/<profile>/env.toml` (non-secret values only, they end up in the registry plain text);
- supports extra `[[junction]]` / `[[copy]]` entries in `profiles/<profile>/windows/targets.toml`.

Anything it replaces is backed up as `*.bak-<timestamp>`. If you change Windows Terminal or Clink settings from their UI, run `python .\scripts\apply.py capture` and commit the result.

Neovim treesitter on Windows needs the official `tree-sitter` CLI (>= 0.26.1, not the npm package) and a C compiler in `PATH`.

## Pinned packages

Pins live in `windows/packages.toml`:

```toml
[[package]]
name = "Git"
winget = "Git.Git"
choco = "git"
version = "2.51.0"

[[package]]
name = "Monaspace Nerd Font"
choco = "nerd-fonts-Monaspace"  # no winget package for this one
version = "3.4.0"
```

```powershell
python .\scripts\windows_packages.py status
python .\scripts\windows_packages.py apply --dry-run
python .\scripts\windows_packages.py apply
python .\scripts\windows_packages.py apply --only Git lazygit
```

Winget is used first. When an entry has both `winget` and `choco`, Chocolatey is used if the Winget package doesn't exist or the Winget command fails. Entries with only `choco` (like the Monaspace Nerd Font) go straight to Chocolatey; those commands need an elevated terminal. To update a package, bump its `version` and run `apply`.

## Windows Terminal

`windows/terminal/settings.json` is deployed by `apply.py`. It has `NixOS-Dotfiles`, PowerShell 7 as the default, the VS 2022 and VS 18 developer command prompts, and keeps `Windows PowerShell` hidden so Terminal doesn't add it back to the menu.

## Proton Pass

`pass-cli` is in `%LOCALAPPDATA%\Programs\ProtonPass` and on the user PATH. Log in once with `pass-cli login`. Use `pass-cli run --env-file .env -- <cmd>` for processes and `pass-cli inject` for templates; `.env` files should only contain `pass://vault/item/field` references. The GitHub SSH key is stored in the Personal vault. No secret values belong in this repo or in `env.toml`.
