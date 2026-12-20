{ ... }:

{
  # Git identity comes from profiles/pro/git.gitconfig (shared with Windows).
  # Work repositories under ~/dev/tpac and ~/workspaces/tpac also pick this
  # identity automatically via includeIf in core/git/gitconfig.common.
  #
  # Add pro-only NixOS / home-manager settings here, or add sibling modules
  # and import them, e.g.:
  #
  # home-manager.users.pcorbineau = {
  #   home.packages = [ ... ];
  #   home.sessionVariables = { ... };
  # };
}
