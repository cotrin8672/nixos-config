{ lib, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ./desktop-server.nix ./ssh-access.nix ./writing.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;
  fileSystems."/boot".options = lib.mkForce [ "umask=0077" ];
  boot.initrd.availableKernelModules = [
    "sd_mod" "ahci" "virtio_pci" "virtio_blk"
  ];
  hardware.enableRedistributableFirmware = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "ja_JP.UTF-8";

  services.displayManager.gdm.enable = true;
  services.displayManager.gdm.autoSuspend = false;
  services.desktopManager.gnome.enable = true;
  users.users.cotrin = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];

  environment.systemPackages = with pkgs; [ neovim ];
  environment.shells = [pkgs.nushell];

  programs.bash.interactiveShellInit = ''
    if [[ $- == *i* ]] && [[ $TERM != dumb ]] && [[ -z $BASH_EXEUTION_STRING ]]; then
      exec ${pkgs.nushell}/bin/nu
    fi
  '';

  system.stateVersion = "26.05";
  services.tailscale.enable = true;
  services.openssh.enable = true;
  services.openssh.openFirewall = false;
}
