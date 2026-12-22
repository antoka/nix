{ inputs, ... }:

{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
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
        community_palette = "Nord Aurora";
        mode = "dark";
        source = "community";
      };
    };
  };
}
