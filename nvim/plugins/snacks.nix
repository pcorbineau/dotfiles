{ pkgs, ... }:
{
  programs.nixvim = {
    plugins = {
      snacks = {
        enable = true;
        settings = {
          bigfile.enabled = true;
          dashboard = {
            enabled = true;
            preset = {
              keys = [
                { icon = " "; key = "f"; desc = "Find File"; action = "function() Snacks.picker.files() end"; }
                { icon = " "; key = "r"; desc = "Recent Files"; action = "function() Snacks.picker.recent() end"; }
                { icon = " "; key = "g"; desc = "Grep"; action = "function() Snacks.picker.grep() end"; }
                { icon = " "; key = "b"; desc = "Buffers"; action = "function() Snacks.picker.buffers() end"; }
                { icon = " "; key = "s"; desc = "Settings"; action = "econfig.nixvim"; }
                { icon = " "; key = "q"; desc = "Quit"; action = "qa"; }
              ];
            };
          };
          indent.enabled = true;
          input.enabled = true;
          picker.enabled = true;
          notifier.enabled = true;
          quickfile.enabled = true;
          scope.enabled = true;
          scroll.enabled = true;
          statuscolumn.enabled = true;
          words.enabled = true;
        };
      };
    };

    extraPlugins = [
      pkgs.vimPlugins.lazy-nvim
    ];

    keymaps = [
      {
        mode = "n";
        key = "<leader>ff";
        action.__raw = "function() Snacks.picker.files() end";
        options.desc = "Snacks: Find Files";
      }
      {
        mode = "n";
        key = "<leader>fa";
        action.__raw = "function() Snacks.picker.files({ hidden = true }) end";
        options.desc = "Snacks: Find All Files (hidden)";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action.__raw = "function() Snacks.picker.grep() end";
        options.desc = "Snacks: Grep";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action.__raw = "function() Snacks.picker.buffers() end";
        options.desc = "Snacks: Buffers";
      }
      {
        mode = "n";
        key = "<leader>fh";
        action.__raw = "function() Snacks.picker.help() end";
        options.desc = "Snacks: Help";
      }
      {
        mode = "n";
        key = "<leader>fr";
        action.__raw = "function() Snacks.picker.resume() end";
        options.desc = "Snacks: Resume";
      }
    ];
  };
}
