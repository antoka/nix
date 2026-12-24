{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "desktop";

  hardware.graphics.enable32Bit = true;

  programs.steam.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    openFirewall = true;
    capSysAdmin = true;
  };

  environment.systemPackages = [ pkgs.gamescope ];
}
