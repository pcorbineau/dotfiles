{ config, pkgs, lib, ... }:

{
  # WSLg does not run a display manager or greetd. This launches Umbriel as a
  # nested Wayland compositor inside WSLg's Wayland session; Noctalia autostarts
  # from Umbriel's config. Experimental: requires WAYLAND_DISPLAY from WSLg.
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "wsl-desktop" ''
      if [ -z "''${WAYLAND_DISPLAY:-}" ]; then
        echo "wsl-desktop: WAYLAND_DISPLAY is not set. Run this from a WSLg session (e.g. Windows Terminal -> NixOS)." >&2
        exit 1
      fi
      # Run Umbriel directly as a nested compositor inside WSLg.
      export WLR_BACKENDS="''${WLR_BACKENDS:-wayland}"
      exec umbriel "$@"
    '')
  ];
}
