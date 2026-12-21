{ pkgs, inputs, ... }:
{
  home-manager.users.antoka = {
    imports = [
      inputs.noctalia.homeModules.default
    ];

    programs.noctalia = {
      enable = true;
      settings = {
        bar.default = {
          capsule = true;
          center = [
            "clock"
            "keyboard_layout"
          ];
          margin_ends = 0;
        };
        location.address = "Billund, Denmark";
        theme = {
          builtin = "Eldritch";
          community_palette = "Nord Aurora";
          mode = "dark";
          source = "community";
          wallpaper_scheme = "m3-content";
        };
      };
    };
  };
}
