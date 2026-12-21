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

  # GitHub over SSH. By hand: the desktop's Bitwarden agent, forwarded (ForwardAgent in the
  # dotfiles); it asks before each use and no private key lives here. Unattended thesis
  # autosync (nvim, every minute): a server-only deploy key with write access to that repo only.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
  environment.etc."ssh/github-personal.pub".text =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE+hg58d/KUIsvHJmpWg7fQhRJKh4P+TopNx0l2FX/BS Github Personal\n";
  programs.ssh.extraConfig = ''
    Host github.com
      User git
      IdentitiesOnly yes
      IdentityFile /etc/ssh/github-personal.pub

    Host github-thesis
      HostName github.com
      User git
      IdentityFile ~/.ssh/thesis_deploy
      IdentitiesOnly yes
  '';
  # Fetch anonymously over HTTPS (works unattended), push over SSH with the forwarded agent.
  programs.git = {
    enable = true;
    config.url."git@github.com:".pushInsteadOf = "https://github.com/";
  };
  # A fixed agent path, so tmux sessions keep working after reconnecting over SSH.
  environment.extraInit = ''
    if [ -n "''${SSH_AUTH_SOCK-}" ] && [ "$SSH_AUTH_SOCK" != "$HOME/.ssh/agent.sock" ] && [ -S "$SSH_AUTH_SOCK" ]; then
      ln -sfn "$SSH_AUTH_SOCK" "$HOME/.ssh/agent.sock"
      export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
    fi
  '';
}
