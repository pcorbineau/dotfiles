{ config, lib, pkgs, ... }:

{
  # Neovim editor and its treesitter parser toolchain.
  # nvim-treesitter (main branch, Neovim 0.12+) installs parsers with the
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

  programs.nushell.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };
}
