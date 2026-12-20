{ config, pkgs, lib, ... }:

{
  home.packages = [ pkgs.oh-my-posh ];

  xdg.configFile."oh-my-posh/theme.omp.json".source =
    ../../core/shell/oh-my-posh/theme.omp.json;

  # Default interactive shell: Nushell (Reedline gives native shift/ctrl+shift selection).
  programs.nushell = {
    enable = true;
    loadSessionVariables = true;

    settings = {
      show_banner = false;
    };

    extraConfig = ''
      # Prompt. Oh My Posh writes its Nushell init to the autoload directory.
      oh-my-posh init nu --config /home/pcorbineau/.config/oh-my-posh/theme.omp.json
    '';
  };

  # Fish remains installed as a fallback shell.
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting
      oh-my-posh init fish --config "$HOME/.config/oh-my-posh/theme.omp.json" | source
    '';
  };
}
