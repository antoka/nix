{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "desktop";

  hardware.graphics.enable32Bit = true;

  environment.systemPackages = with pkgs; [
    steam
    gamescope
  ];
}
