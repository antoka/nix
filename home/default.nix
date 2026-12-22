{ ... }:

{
  imports = [
    ./alacritty.nix
    ./git.nix
    ./gtk.nix
    ./niri.nix
    ./noctalia.nix
    ./packages.nix
    ./vim.nix
  ];

  home.username = "antoka";
  home.homeDirectory = "/home/antoka";

  home.stateVersion = "25.11";
}
