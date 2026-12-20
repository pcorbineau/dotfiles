{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
    inputs.umbriel.homeModules.default
    inputs.luciole.homeModules.default
  ];

  # Shared TOML configs from core/config/ so Windows and NixOS use the same
  # baseline files where applicable.
  programs.noctalia = {
    enable = true;
    settings = ../../core/config/noctalia/config.toml;
  };

  programs.umbriel = {
    enable = true;
    settings = ../../core/config/umbriel/config.toml;
  };

  programs.luciole = {
    enable = true;
    settings = ../../core/config/luciole/config.toml;
  };
}
