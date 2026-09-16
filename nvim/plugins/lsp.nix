{ pkgs, ... }:
{
  programs.nixvim = {
    plugins = {
      lsp = {
        enable = true;
        servers = {
          lua_ls.enable = true;
          nixd.enable = true;
          clangd.enable = true;
        };
      };
    };

    extraPackages = with pkgs; [
      nixd
      nixfmt
      lua-language-server
    ];
  };
}
