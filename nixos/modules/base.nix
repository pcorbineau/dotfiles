{ config, pkgs, lib, ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  time.timeZone = "Europe/Paris";

  users.users.pcorbineau = {
    isNormalUser = true;
    description = "Paul Corbineau";
    extraGroups = [ "wheel" ];
    shell = pkgs.nushell;
  };

  environment.shells = with pkgs; [
    nushell
    fish
  ];

  programs.fish.enable = true;

  environment.systemPackages = with pkgs; [
    git
    neovim
    ripgrep
    fd
    python3
    delta
  ];
}
