{ pkgs, ... }:

{
  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";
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
  hardware.graphics.enable32Bit = true;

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
  environment.systemPackages = with pkgs; [
    vim
    git
    gh
    wget
    alacritty
    fuzzel
    mako
    croc
    firefox
    nemo-with-extensions
    bibata-cursors
    keepassxc
    qimgv
    brightnessctl
    plexamp
    proton-vpn
    obsidian
    vscode
    signal-desktop
    inkscape
    thunderbird
    parted
    e2fsprogs
    dosfstools
    ntfs3g
    exfatprogs
    mc
    exiftool
    ffmpeg
    devenv
    steam
    gamescope
    fastfetch
    gvfs
    (python3.withPackages (
      python-pkgs: with python-pkgs; [
        libzim
      ]
    ))
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    font-awesome
  ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.variables.EDITOR = "vim";
  environment.variables.QS_ICON_THEME = "Tela";

  services.xserver.enable = true;
  services.xserver.displayManager.lightdm = {
    enable = true;
    greeters.mini.enable = true;
    greeters.mini.user = "antoka";
  };

  programs.niri = {
    enable = true;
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

  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
  };

  # Keep at the release from initial install; do not bump with upgrades.
  system.stateVersion = "25.11";
}
