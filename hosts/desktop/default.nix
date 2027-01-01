{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "desktop";

  hardware.graphics.enable32Bit = true;

  # No usable TPM on this desktop; avoid systemd waiting for /dev/tpm0 and /dev/tpmrm0.
  systemd.tpm2.enable = false;
  boot.initrd.systemd.tpm2.enable = false;

  programs.steam.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    openFirewall = true;
    capSysAdmin = true;
  };

  environment.systemPackages = [ pkgs.gamescope ];
}
