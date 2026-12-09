{
  programs.kugutsu = {
    enable = true;
  };

  xdg.configFile."kugutsu/init.lua" = {
    source = ./init.lua;
  };
}
