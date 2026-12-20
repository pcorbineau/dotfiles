{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/desktop-noctalia.nix
  ];

  networking.hostName = "nixos-desktop";

  # Bare-metal login user. TODO: change this initial password on first login
  # (or replace it with `hashedPasswordFile` / `hashedPassword`).
  users.users.pcorbineau = {
    initialPassword = "changeme";
    extraGroups = [
      "networkmanager"
      "video"
      "audio"
      "input"
      "render"
      "dialout"
    ];
  };

  # Services used by Noctalia (Wi-Fi, Bluetooth, battery, power profiles).
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  # Noctalia Greeter (greetd-based). Keep this as the only display manager;
  # do not enable GDM/SDDM alongside it. Umbriel's session is registered by
  # programs.umbriel.enable in modules/desktop-noctalia.nix.
  services.displayManager.noctalia-greeter.enable = true;

  system.stateVersion = "26.05";
}
