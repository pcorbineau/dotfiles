{ config, pkgs, lib, ... }:

{
  home.packages = [ pkgs.oh-my-posh ];

  xdg.configFile."oh-my-posh/theme.omp.json".source =
    ../../core/shell/oh-my-posh/theme.omp.json;

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      oh-my-posh init fish --config "$HOME/.config/oh-my-posh/theme.omp.json" | source
    '';
  };
}
