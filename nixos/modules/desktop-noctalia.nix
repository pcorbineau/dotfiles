{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.luciole.nixosModules.default
  ];

  # Umbriel compositor: package, session entry, graphics support and the
  # xdg-desktop-portal-umbriel setup (which already prefers Luciole for file dialogs).
  programs.umbriel.enable = true;

  # Luciole file manager (also available as the FileChooser portal backend).
  programs.luciole.enable = true;

  services.gvfs.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = with pkgs; [
    kitty
    wl-clipboard
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.monaspace
  ];
}
