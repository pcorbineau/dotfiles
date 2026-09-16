{ pkgs, ... }:
{
  programs.nixvim = {
    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        name = "compile-mode-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "ej-shafran";
          repo = "compile-mode.nvim";
          tag = "v5.14.0";
          hash = "sha256-cUh3ekDENsVH/XVEHeV7KVKTIlkoht+rHtXnR3C+lGY=";
        };
        dependencies = [
          pkgs.vimPlugins.plenary-nvim
          pkgs.vimPlugins.baleia-nvim
        ];
      })
    ];

    extraConfigLua = ''
      vim.g.compile_mode = {
        input_word_completion = true,
        default_command = "",
      }
    '';

    keymaps = [
      {
        mode = "n";
        key = "<leader>bb";
        action = "<CMD>Compile<CR>";
        options.desc = "CompileMode : Compile";
      }
      {
        mode = "n";
        key = "<leader>br";
        action = "<CMD>Recompile<CR>";
        options.desc = "CompileMode : Recompile";
      }
    ];
  };
}
