{ pkgs, ... }:

{
  users.groups.dufs = {};
  users.groups.storage = {};

  users.users.dufs = {
    isSystemUser = true;
    group = "dufs";
    extraGroups = [ "storage" ];
  };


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
      BindPaths = [ "/var/lib/dufs/zotero:/srv/server-data/zotero" ];
      ReadWritePaths = [ "/srv/server-data/zotero" ];
    };
  };
}
