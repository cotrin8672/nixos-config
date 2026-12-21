{ lib, pkgs, ... }:
{
  imports = [
    ./server-services/tailscale-serve.nix
    ./server-services/vaultwarden.nix
    ./server-services/dufs.nix
    ./server-services/gatus.nix
    ./server-services/samba.nix
  ];

  boot.swraid.enable = true;
  # No mail on this host: RAID events (Fail, DegradedArray, ...) go to the journal at crit.
  boot.swraid.mdadmConf = "PROGRAM ${pkgs.writeShellScript "mdadm-event" ''
    ${pkgs.util-linux}/bin/logger -p daemon.crit -t mdadm -- "$*"
  ''}";

  fileSystems."/srv/server-data" = {
    device = "/dev/disk/by-uuid/d5d552c9-7e4d-42fb-81b8-bf3b3a90aff9";
    fsType = "ext4";
    options = [ "nofail" "noatime" "nodev" "nosuid" ];
  };

  systemd.services.samba-smbd.unitConfig.RequiresMountsFor =
    lib.mkForce "/var/lib/samba /srv/server-data";
  systemd.services.dufs.after = [ "srv-server\\x2ddata.mount" ];

  users.users.cotrin.extraGroups = [ "storage" ];
  users.users.share.uid = 450;
  users.users.dufs.uid = 451;
  users.groups.storage.gid = 450;
  users.groups.dufs.gid = 451;
}
