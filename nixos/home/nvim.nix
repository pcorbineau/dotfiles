{ config, lib, pkgs, ... }:

{
  # Neovim configuration: keep the pcorbineau/neovim config as a normal,
  # mutable git clone at ~/.config/nvim. Do NOT use home-manager's
  # `programs.neovim`, because it manages ~/.config/nvim/init.lua and would
  # overwrite the clone's init.lua with a store symlink.
  #
  # Clone on first activation; update it later with `git -C ~/.config/nvim pull`.
  home.activation.cloneNeovimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    nvim_config_dir="${config.xdg.configHome}/nvim"
    if [ ! -d "$nvim_config_dir/.git" ]; then
      if [ -e "$nvim_config_dir" ]; then
        echo "cloneNeovimConfig: $nvim_config_dir exists but is not a git clone; leaving it untouched" >&2
      else
        run mkdir -p "${config.xdg.configHome}"
        run ${pkgs.git}/bin/git clone https://github.com/pcorbineau/neovim.git "$nvim_config_dir"
      fi
    fi
  '';
}
