{ pkgs, ... }:
{
  programs = {
    nixvim = {
      enable = true;
      viAlias = true;

      clipboard = {
        providers.wl-copy.enable = pkgs.stdenv.hostPlatform.isLinux;
        register = "unnamedplus";
      };

      imports = [
        ./global.nix
        ./opt.nix
        ./keymap.nix
        ./colorscheme.nix

        ./plugin/lsp.nix
        ./plugin/pantran.nix
        ./plugin/snacks.nix
        ./plugin/noice.nix
        ./plugin/blink_cmp.nix
        ./plugin/live-share.nix
        ./plugin/mini.nix
      ];

    };
  };
}
