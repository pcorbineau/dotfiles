# Windows dotfiles

Requirements: Python 3.11+ (uses `tomllib`), Git, `winget`; Chocolatey only for packages without a Winget package or as fallback.

## Apply dotfiles

```powershell
cd C:\Users\pcorbineau\dotfiles

python .\scripts\apply.py apply --profile personal --dry-run   # preview
python .\scripts\apply.py apply --profile personal             # apply
python .\scripts\apply.py status --profile personal            # verify sync
python .\scripts\apply.py capture                              # pull WT/Clink changes back into repo
```

Switch profiles with `--profile pro` (currently only changes Git identity) and inspect with `status --profile pro`.

`apply.py` manages:

- `~/.gitconfig` rendered from `core/git/gitconfig.common` + `windows/git/gitconfig.windows` + `profiles/<profile>/git.gitconfig` + `core/git/gitconfig.includeIf`; also writes `~/.config/git/tpac.gitconfig` for work directories.
- NTFS directory junctions: `~/.config/lsd`, `~/.config/lazygit`, `~/.config/btop`.
- File copies: `~/.config/opencode/opencode.jsonc`, Windows Terminal `settings.json`, `%LOCALAPPDATA%\clink\clink_settings`.
- Neovim: clones/fast-forwards `pcorbineau/neovim` into `~/.config/nvim` and sets `XDG_CONFIG_HOME=%USERPROFILE%\.config`. Needs the official `tree-sitter` CLI (>= 0.26.1, not npm) and a C compiler in PATH for the configured parser install-all.
- Optional profile env: `profiles/<profile>/env.toml` entries are set as user environment variables. **Non-secret values only** (e.g. region, hostnames) — they live in plain text in the registry. Never put tokens or passwords there; use Proton Pass `pass://` references instead.
- Optional profile files: `profiles/<profile>/windows/targets.toml` supports extra `[[junction]]` / `[[copy]]` entries using the same format as `windows/targets.toml`.

Files that differ from the repo are backed up as `*.bak-<timestamp>` before being replaced. Windows Terminal rewrites its own `settings.json` when edited via the UI; run `capture` to bring changes back into the repo.

## Pinned packages (Winget + Chocolatey fallback)

Package pins live in `windows/packages.toml`:

```toml
[[package]]
name = "Git"
winget = "Git.Git"
choco = "git"          # fallback if winget package is missing/fails
version = "2.51.0"

[[package]]
name = "Monaspace Nerd Font"
choco = "nerd-fonts-Monaspace"   # winget has no package for this example
version = "3.4.0"
```

```powershell
python .\scripts\windows_packages.py status
python .\scripts\windows_packages.py apply --dry-run
python .\scripts\windows_packages.py apply
python .\scripts\windows_packages.py apply --only Git lazygit
```

How it works:

- `winget` is preferred. In `packages.toml` entries with both `winget` and `choco`, Winget is tried first; if the package does not exist in Winget or the Winget command fails, Chocolatey is used as fallback.
- `choco`-only entries (e.g. `Monaspace Nerd Font`) are installed/updated through Chocolatey.
- Versions are pinned; bump `version` in `packages.toml` then run `apply`. Installed versions are checked with `winget list` / `choco list`.
- Chocolatey actions require an **elevated** terminal (Run as Administrator); Winget actions usually run as the user.
- Current `status` on this machine: all pinned packages match installed versions.

## Windows Terminal

`settings.json` is managed by `apply.py` and deployed to `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`.

- Profiles include `NixOS-Dotfiles` (`wsl.exe -d NixOS-Dotfiles --cd /home/pcorbineau`), `PowerShell 7` as default, `Developer Command Prompt for VS 2022` and `VS 18`.
- `Windows PowerShell` is kept as a hidden profile so Windows Terminal does not re-add it visibly.
- If you change settings in the Windows Terminal UI, run `python .\scripts\apply.py capture`, then commit.

## Secrets (Proton Pass)

- No secrets are stored in this repo. Use Proton Pass items and `pass://vault/item/field` references in `.env` files.
- Windows has Proton Pass desktop and `pass-cli` at `%LOCALAPPDATA%\Programs\ProtonPass` (on user PATH).
- Login: `pass-cli login`; session/key is stored in Windows Credential Manager.
- Inject: `pass-cli run --env-file .env -- <command>` or `pass-cli inject --in-file template --out-file output`.
- SSH keys: import/store in Proton Pass; existing `GitHub - Fractal Windows 11` key is in the Personal vault.
