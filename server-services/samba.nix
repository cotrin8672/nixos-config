{ ... }:

{
  users.users.share = {
    isSystemUser = true;
    group = "storage";
  };

  services.samba = {
    enable = true;

    nmbd.enable = false;
    winbindd.enable = false;

    openFirewall = false;

    settings = {
      global = {
        security = "user";

	"smb ports" = "445";
      };

      share = {
        path = "/srv/server-data/share";

	browseable = "yes";
	"read only" = "no";
	"guest ok" = "no";

	"valid users" = "share";

	"create mask" = "0640";
	"directory mask" = "0750";
      };
    };
  };


  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 445 ];
}
