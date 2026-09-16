{ config, ... }:
{
  programs.nixvim = {
    plugins.treesitter = {
      enable = true;
      highlight.enable = true;
      indent.enable = true;
      folding.enable = true;
      grammarPackages = config.programs.nixvim.plugins.treesitter.package.allGrammars;
    };
  };
}
