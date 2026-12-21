{ pkgs, ... }:

{
  home.username = "antoka";
  home.homeDirectory = "/home/antoka";

  home.stateVersion = "25.11";

  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "Tela";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      user.name = "Adam Antok";
      user.email = "adam@antok.me";
    };
  };

  # niri config

  xdg.configFile."niri/config.kdl".source = ./home/niri/config.kdl;

  programs.vim = {
    enable = true;
    extraConfig = ''
      set number
      set relativenumber
      set clipboard=unnamedplus
      filetype plugin indent on
      set autoindent
      set smartindent
      set smarttab
    '';
  };

  programs.alacritty.enable = true;
  programs.alacritty.theme = "nord";
  programs.alacritty.settings = {
    window.decorations = "None";
    window.padding.x = 6;
    window.padding.y = 6;
    font.size = 10.0;
    font.normal.family = "JetBrainsMono Nerd Font";
    font.normal.style = "ExtraLight";
  };
}
