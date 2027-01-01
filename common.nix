{ pkgs, ... }:

{
  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.firewall.checkReversePath = false;

  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Copenhagen";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "da_DK.UTF-8";
    LC_IDENTIFICATION = "da_DK.UTF-8";
    LC_MEASUREMENT = "da_DK.UTF-8";
    LC_MONETARY = "da_DK.UTF-8";
    LC_NAME = "da_DK.UTF-8";
    LC_NUMERIC = "da_DK.UTF-8";
    LC_PAPER = "da_DK.UTF-8";
    LC_TELEPHONE = "da_DK.UTF-8";
    LC_TIME = "da_DK.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "dk";
    variant = "";
  };
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  hardware.graphics.enable = true;

  # Configure console keymap
  console.keyMap = "dk-latin1";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.antoka = {
    isNormalUser = true;
    description = "Adam Antok";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    uid = 1000;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "antoka"
  ];
  nix.settings.auto-optimise-store = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  environment.systemPackages = with pkgs; [
    wget
    bibata-cursors
    brightnessctl
    parted
    e2fsprogs
    dosfstools
    ntfs3g
    exfatprogs
    xwayland-satellite
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.variables.EDITOR = "vim";

  services.xserver.enable = true;
  services.xserver.displayManager.lightdm = {
    enable = true;
    greeters.mini.enable = true;
    greeters.mini.user = "antoka";
  };

  programs.niri = {
    enable = true;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  xdg.mime.defaultApplications = {
    "application/pdf" = "firefox.desktop";
  };

  # autodiscovery of network printers
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
  };

  hardware.printers.ensurePrinters = [
    {
      name = "Brother_MFC_L3730CDN_series";
      description = "Brother MFC-L3730CDN series";
      deviceUri = "ipp://192.168.88.171/ipp/print";
      model = "everywhere";
    }
  ];

  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
  };

  # Keep at the release from initial install; do not bump with upgrades.
  system.stateVersion = "25.11";
}
