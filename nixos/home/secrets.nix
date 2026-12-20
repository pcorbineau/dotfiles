{ config, lib, pkgs, ... }:

{
  # Proton Pass CLI: resolve `pass://vault/item/field` secret references
  # (`pass-cli run`, `pass-cli inject`) and serve SSH keys from Proton Pass.
  # Authentication is interactive (`pass-cli login`); no secrets are stored here.
  home.packages = [ pkgs.proton-pass-cli ];
}
