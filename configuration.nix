# Generate hardware-configuration.nix on the target machine; see README.md.
{ lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ./services/tailscale.nix
    ./services/vaultwarden.nix
    ./services/dufs.nix
    ./services/tailscale-serve.nix
    ./services/gatus.nix
    ./services/samba.nix
  ];

  # Defaults for an x86_64 UEFI desktop. Override for a different boot setup.
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Tokyo";

  # NixOS-WSL used to create this user. Set its password on the target machine.
  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "storage" ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = with pkgs; [
    neovim
  ];
  environment.shells = [ pkgs.nushell ];

  programs.bash.interactiveShellInit = ''
    if [[ $- == *i* ]] && [[ $TERM != dumb ]] && [[ -z $BASH_EXECUTION_STRING ]]; then
      exec ${pkgs.nushell}/bin/nu
    fi
  '';

  networking.hostName = "nixos";

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.nixos = import ./home.nix;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
