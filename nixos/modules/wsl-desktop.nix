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
      # WSLg exports WAYLAND_DISPLAY=wayland-0, but NixOS systemd sets
      # XDG_RUNTIME_DIR=/run/user/<uid> where the WSLg socket does not live.
      # Point libwayland at the WSLg socket explicitly when needed.
      runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      if [ ! -S "$runtime_dir/$WAYLAND_DISPLAY" ] && [ -S "/mnt/wslg/runtime-dir/$WAYLAND_DISPLAY" ]; then
        export WAYLAND_DISPLAY="/mnt/wslg/runtime-dir/$WAYLAND_DISPLAY"
      fi
      # Run Umbriel directly as a nested compositor inside WSLg.
      export WLR_BACKENDS="''${WLR_BACKENDS:-wayland}"
      exec umbriel "$@"
    '')
  ];
}
