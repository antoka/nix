{ ... }:

{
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
