{
  # Import all plugin modules
  imports = [
    ./plugins/onedark.nix
    ./plugins/treesitter.nix
    ./plugins/lsp.nix
    ./plugins/snacks.nix
    ./plugins/oil.nix
    ./plugins/which-key.nix
    ./plugins/lualine.nix
    ./plugins/dropbar.nix
    ./plugins/blink-cmp.nix
    ./plugins/copilot.nix
    ./plugins/compile-mode.nix
  ];

  programs.nixvim = {
    # General Neovim options
    opts = {
      number = true;
      relativenumber = true;
      undofile = true;
      splitbelow = true;
      splitright = true;
      expandtab = true;
      tabstop = 4;
      shiftwidth = 0;
    };

    globals.mapleader = " ";

    # Diagnostics
    diagnostic = {
      settings.virtual_lines.current_line = true;
    };
  };
}
