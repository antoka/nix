{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "desktop";

  hardware.graphics.enable32Bit = true;

  programs.steam.enable = true;

  environment.systemPackages = [ pkgs.gamescope ];
}
