{
  programs.nixvim = {
    plugins.dropbar = {
      enable = true;
    };

    # Transparent winbar background
    highlightOverride = {
      WinBar.bg = "NONE";
    };
  };
}
