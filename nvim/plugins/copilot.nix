{ pkgs, ... }:
{
  programs.nixvim = {
    plugins.copilot-lua = {
      enable = true;
      settings = {
        server = {
          type = "binary";
          custom_server_filepath = "${pkgs.copilot-language-server}/bin/copilot-language-server";
        };
        panel = {
          enabled = true;
          auto_refresh = true;
        };
        suggestion = {
          enabled = true;
          auto_trigger = true;
          hide_during_completion = true;
        };
      };
    };

    extraPackages = with pkgs; [
      unzip
      copilot-language-server
    ];
  };
}
