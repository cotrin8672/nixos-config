{ ... }:

{
  services.vaultwarden = {
    enable = true;
    dbBackend = "sqlite";
    backupDir = "/var/backup/vaultwarden";

    config = {
      DOMAIN = "https://nixos.tail5947dd.ts.net/vaultwarden/";

      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;

      SIGNUPS_ALLOWED = true;
      INVITATIONS_ALLOWED = false;
    };
  };
}
