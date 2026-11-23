{ pkgs, ... }:

{
  users.groups.dufs = {};
  users.groups.storage = {};

  users.users.dufs = {
    isSystemUser = true;
    group = "dufs";
    extraGroups = [ "storage" ];
  };

  systemd.tmpfiles.rules = [
    "d /srv/storage        0750 root  storage - -"
    "d /srv/storage/zotero 0750 dufs  dufs    - -"
  ];

  systemd.services.dufs = {
    description = "dufs file and WebDAV server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    serviceConfig = {
      User = "dufs";
      Group = "dufs";
      StateDirectory = "dufs";
      StateDirectoryMode = "0750";

      # Credentials live on the machine, outside Git and the Nix store.
      ExecStart = "${pkgs.dufs}/bin/dufs --config /var/lib/dufs/config.yaml";

      Restart = "on-failure";
      RestartSec = "2s";
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectHome = true;
      ProtectSystem = "full";
      ReadWritePaths = [ "/srv/storage/zotero" ];
    };
  };
}
