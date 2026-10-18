{ pkgs, ... }:
{
  imports = [
    ./common.nix
    ./gui/wezterm.nix
  ];

  home.packages = with pkgs; [
    # Homebrew から移行
    go
  ];
}
