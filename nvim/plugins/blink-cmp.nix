{
  programs.nixvim = {
    plugins.blink-cmp = {
      enable = true;
      setupLspCapabilities = true;
    };
  };
}
