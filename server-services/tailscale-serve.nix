{ config, ... }:

{
  systemd.services.tailscale-serve = {
    description = "Configure Tailscale Serve routes";

    after = [
      "tailscaled.service"
      "vaultwarden.service"
      "dufs.service"
      "gatus.service"
    ];

    wants = [
      "tailscaled.service"
      "vaultwarden.service"
      "dufs.service"
      "gatus.service"
    ];

    wantedBy = [
      "multi-user.target"
    ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = "5s";
    };

    script = ''
      ${config.services.tailscale.package}/bin/tailscale serve reset

      ${config.services.tailscale.package}/bin/tailscale serve \
        --bg \
	--yes \
	--https=443 \
	http://127.0.0.1:8080

      ${config.services.tailscale.package}/bin/tailscale serve \
        --bg \
	--yes \
	--https=443 \
	--set-path=/vaultwarden \
	http://127.0.0.1:8222/vaultwarden

      ${config.services.tailscale.package}/bin/tailscale serve \
        --bg \
	--yes \
	--https=443 \
	--set-path=/dufs \
	http://127.0.0.1:5000/dufs
    '';
  };
}
