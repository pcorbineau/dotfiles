{
  description = "pcorbineau dotfiles - NixOS (WSL + bare-metal) with Noctalia suite";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia suite: use the cachix branches and do NOT override their nixpkgs
    # input (with `follows`), otherwise pre-built binaries from the cache miss.
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel/cachix";
    };

    luciole = {
      url = "github:noctalia-dev/luciole/cachix";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nixos-wsl,
      noctalia,
      umbriel,
      luciole,
    }:
    let
      system = "x86_64-linux";
      hostNames = [
        "wsl"
        "desktop"
      ];
      profileNames = [
        "personal"
        "pro"
      ];

      hostModules = {
        wsl = ./nixos/hosts/wsl;
        desktop = ./nixos/hosts/desktop;
      };
      profileModules = {
        personal = ./nixos/profiles/personal;
        pro = ./nixos/profiles/pro;
      };

      mkHost =
        host: profile:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
            hostName = host;
            profileName = profile;
          };
          modules = [
            hostModules.${host}
            profileModules.${profile}
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "hm-backup";
              home-manager.extraSpecialArgs = {
                inherit inputs;
                hostName = host;
                profileName = profile;
              };
              home-manager.users.pcorbineau = import ./nixos/home;
            }
          ];
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.listToAttrs (
        builtins.concatMap (
          host:
          map (profile: {
            name = "${host}-${profile}";
            value = mkHost host profile;
          }) profileNames
        ) hostNames
      );
    };
}
