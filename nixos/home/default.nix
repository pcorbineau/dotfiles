{ config, pkgs, lib, inputs, hostName, profileName, ... }:

{
  imports = [
    ./shell.nix
    ./git.nix
    ./nvim.nix
    ./neovim.nix
    ./cli.nix
    ./noctalia.nix
    ./dev.nix
    ./secrets.nix
  ];

  home = {
    username = "pcorbineau";
    homeDirectory = "/home/pcorbineau";
    stateVersion = "26.05";
  };
}
