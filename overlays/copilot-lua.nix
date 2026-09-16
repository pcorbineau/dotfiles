final: prev:

{
  vimPlugins = prev.vimPlugins // {
    copilot-lua = prev.vimPlugins.copilot-lua.overrideAttrs (old: {
      version = "3.1.4";
      src = final.fetchFromGitHub {
        owner = "zbirenbaum";
        repo = "copilot.lua";
        tag = "v3.1.4";
        hash = "sha256-my1i//xS11rx1d+zaDAv/vhfIlw4dS9fOA98SPmJdyY=";
      };
    });
  };
}
