{ ... }:
{
  users.users.cotrin.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFetYW4yQITZdxeI4fwGObI8UqJibJuyXxi2H/vXCQSZ my-nixos"
  ];
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
  services.tailscale.extraSetFlags = [ "--ssh=false" ];
}
