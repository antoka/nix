{ pkgs, ... }:

let
  cliamp = pkgs.callPackage ../modules/cliamp/package.nix { };
  opencode = pkgs.callPackage ../modules/opencode/package.nix { };
in
{
  home.packages = with pkgs; [
    cliamp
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
    opencode
    (python3.withPackages (
      python-pkgs: with python-pkgs; [
        libzim
      ]
    ))
  ];
}
