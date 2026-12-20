{ config, lib, pkgs, ... }:

{
  # Proton Pass CLI: resolve `pass://vault/item/field` secret references
  # (`pass-cli run`, `pass-cli inject`) and serve SSH keys from Proton Pass.
  # Authentication is interactive (`pass-cli login`); no secrets are stored here.
  home.packages = [
    pkgs.proton-pass-cli
    pkgs.openssh
  ];

  home.sessionVariables = {
    # WSL's kernel keyring is cleared when the distro shuts down, which makes
    # pass-cli force a logout. Keep its local encryption key in a 0600 file in
    # the session directory instead so the login survives WSL restarts.
    PROTON_PASS_KEY_PROVIDER = "fs";
    # SSH keys served by the Proton Pass SSH agent (see systemd user unit below).
    SSH_AUTH_SOCK = "/home/pcorbineau/.ssh/proton-pass-agent.sock";
  };

  # Serve SSH keys stored in Proton Pass as the user's SSH agent.
  # Requires one interactive `pass-cli login` first.
  systemd.user.services.proton-pass-ssh-agent = {
    Unit = {
      Description = "Proton Pass SSH agent";
      After = [ "default.target" ];
    };
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/.ssh";
      ExecStart = "${pkgs.proton-pass-cli}/bin/pass-cli ssh-agent start --socket-path %h/.ssh/proton-pass-agent.sock";
      Environment = [
        "PROTON_PASS_KEY_PROVIDER=fs"
      ];
      Restart = "on-failure";
      RestartSec = 10;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
