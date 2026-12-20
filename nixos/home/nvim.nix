{ config, lib, pkgs, ... }:

{
  # Install Neovim without home-manager's `programs.neovim`, because that module
  # manages ~/.config/nvim/init.lua and would overwrite the init.lua of the
  # pcorbineau/neovim git clone with a store symlink.
  #
  # nvim-treesitter (main branch, Neovim 0.12+) installs parsers using the
  # standalone tree-sitter CLI, tar/curl and a C compiler.
  home.packages = [
    pkgs.neovim
    pkgs.tree-sitter
    pkgs.gcc
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  programs.fish.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };

  # Keep the pcorbineau/neovim config as a normal, mutable git clone so that
  # lazy.nvim can update lazy-lock.json. Clone on first activation; update it
  # later with `git -C ~/.config/nvim pull`.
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
