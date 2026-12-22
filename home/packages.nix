{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
    croc
    devenv
    exiftool
    fastfetch
    ffmpeg
    firefox
    gh
    gvfs
    inkscape
    keepassxc
    mc
    nemo-with-extensions
    obsidian
    plexamp
    proton-vpn
    qimgv
    signal-desktop
    thunderbird
    vscode
    inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default
    (python3.withPackages (
      python-pkgs: with python-pkgs; [
        libzim
      ]
    ))
  ];
}
