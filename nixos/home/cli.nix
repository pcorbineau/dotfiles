{ config, pkgs, lib, ... }:

{
  # Shared CLI configuration files (also deployed on Windows by scripts/apply.py).
  xdg.configFile = {
    "lsd/config.yaml".source = ../../core/config/lsd/config.yaml;
    "lazygit/config.yml".source = ../../core/config/lazygit/config.yml;
    "opencode/opencode.jsonc".source = ../../core/config/opencode/opencode.jsonc;
    "btop/btop.conf".source = ../../core/config/btop/btop.conf;
  };
}
