{
  programs.nixvim = {
    plugins.oil = {
      enable = true;
      settings = {
        skip_confirm_for_simple_edits = true;
        view_options.show_hidden = true;
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "-";
        action = "<CMD>Oil<CR>";
        options.desc = "Oil";
      }
    ];
  };
}
