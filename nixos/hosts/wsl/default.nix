{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.nixos-wsl.nixosModules.default
    ../../modules/base.nix
    ../../modules/desktop-noctalia.nix
    ../../modules/wsl-desktop.nix
  ];

  wsl = {
    enable = true;
    defaultUser = "pcorbineau";
  };

  networking.hostName = "pcorbineau-wsl";

  # WSL convenience: the default user can sudo without a password.
  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
