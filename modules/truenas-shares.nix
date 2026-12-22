{
  config,
  lib,
  pkgs,
  ...
}:

let
  shares = [
    "private"
    "media"
    "fenykeptar"
  ];

  mkShare = share: {
    device = "//192.168.88.3/${share}";
    fsType = "cifs";
    options = [
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=60"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
      "credentials=/etc/nixos/smb-secrets"
      "uid=${toString config.users.users.antoka.uid}"
      "gid=${toString config.users.groups.users.gid}"
    ];
  };
in
{
  environment.systemPackages = [ pkgs.cifs-utils ];

  fileSystems = lib.genAttrs' shares (share: lib.nameValuePair "/mnt/${share}" (mkShare share));
}
