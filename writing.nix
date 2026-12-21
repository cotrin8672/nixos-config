# Thesis/TeX writing over SSH: nvim + pi from the dotfiles, retex builds, Mason LSPs.
{ lib, pkgs, ... }:
{
  # Mason and other prebuilt Linux binaries expect /lib64/ld-linux-x86-64.so.2.
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [ icu ]; # marksman (.NET) needs ICU

  environment.systemPackages = with pkgs; [
    (callPackage ./pkgs/retex.nix { })
    (callPackage ./pkgs/texres.nix { })
    pi-coding-agent
    # nvim: lazy.nvim, treesitter parsers, Mason installers, snacks images
    git gcc gnumake tree-sitter nodejs deno unzip wget curl gzip imagemagick
    # general CLI
    ripgrep fd fzf zoxide gh ghq chezmoi tmux direnv
  ];

  # On `nixos-rebuild switch` (and at login), as cotrin: pull the dotfiles and apply only
  # these targets, since the dotfiles mix desktop and server settings.
  system.userActivationScripts.dotfiles = ''
    if [ "$USER" = cotrin ]; then (
      export PATH=${lib.makeBinPath [ pkgs.chezmoi pkgs.git ]}:$PATH
      src=$HOME/.local/share/chezmoi
      [ -d "$src/.git" ] || chezmoi init https://github.com/cotrin8672/dotfiles.git
      git -C "$src" pull --ff-only --autostash
      chezmoi apply --force ~/.config/nvim ~/.pi ~/.config/nushell ~/.texresfmt.toml
    ) || echo "dotfiles: sync failed, see above" >&2; fi
  '';

  # Thesis autosync (nvim, every minute) pushes with a server-only deploy key:
  # write access to cotrin8672/thesis only, so the Bitwarden keys never leave the desktops.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
  programs.ssh.extraConfig = ''
    Host github-thesis
      HostName github.com
      User git
      IdentityFile ~/.ssh/thesis_deploy
      IdentitiesOnly yes
  '';
}
