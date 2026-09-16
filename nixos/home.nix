{
  pkgs,
  config,
  inputs,
  ...
}:
let
  copilotOverlay = final: prev: {
    vimPlugins = prev.vimPlugins // {
      copilot-lua = prev.vimPlugins.copilot-lua.overrideAttrs (old: {
        version = "3.1.4";
        src = final.fetchFromGitHub {
          owner = "zbirenbaum";
          repo = "copilot.lua";
          tag = "v3.1.4";
          hash = "sha256-my1i//xS11rx1d+zaDAv/vhfIlw4dS9fOA98SPmJdyY=";
        };
      });
    };
  };
in
{
  imports = [
    ./zen-browser.nix
    inputs.nixvim.homeModules.nixvim
    ../nvim
  ];
  home.packages = with pkgs; [
    lsd
    strawberry
  ];
  programs.lazygit.enable = true;
  programs.git = {
    enable = true;
    settings = {
      user.name = "Paul Corbineau";
      user.email = "paulcorbineau@gmail.com";
    };
  };
  programs.ghostty.enable = true;
  programs.rofi.enable = true;
  programs.waybar = {
    enable = true;
    settings = {
      main = {
        modules-right = [ "clock" ];
      };
    };
    style = # css
      ''
        * {
          font-family: MonaspiceNe Nerd Font Propo;
          font-size: 16px;
        }
                  		    '';
  };
  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    nixpkgs = {
      source = pkgs.path;
      overlays = [ copilotOverlay ];
    };
  };

  # Dark Mode
  dconf = {
    settings = {
      "org/gnome/desktop/interface" = {
        gtk-theme = "gruvbox-dark";
        color-scheme = "prefer-dark";
      };
    };
  };

  programs.opencode = {
    enable = true;
  };

  home.stateVersion = "26.05";
}
