{ config, pkgs, lib, inputs, hostName, profileName, ... }:

{
  imports = [
    ./shell.nix
    ./git.nix
    ./nvim.nix
    ./cli.nix
    ./noctalia.nix
  ];

  home = {
    username = "pcorbineau";
    homeDirectory = "/home/pcorbineau";
    stateVersion = "26.05";
  };
}
