{ config, pkgs, lib, ... }:

{
  # Shared CLI tools (installed for both personal and pro profiles, all hosts).
  home.packages = [
    pkgs.lsd
    pkgs.lazygit
  ];

  # Shared CLI configuration files (also deployed on Windows by scripts/apply.py).
  xdg.configFile = {
    "lsd/config.yaml".source = ../../core/config/lsd/config.yaml;
    "lazygit/config.yml".source = ../../core/config/lazygit/config.yml;
    "opencode/opencode.jsonc".source = ../../core/config/opencode/opencode.jsonc;
    "btop/btop.conf".source = ../../core/config/btop/btop.conf;
  };
}
