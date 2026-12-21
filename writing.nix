# Thesis/TeX writing over SSH: nvim + pi from the dotfiles, retex builds, Mason LSPs.
{ pkgs, ... }:
let
  # The dotfiles follow the desktop's latest nushell, neovim and pi; 26.05 lags behind them.
  # Bump: rev from `nix flake metadata github:NixOS/nixpkgs/nixos-unstable`,
  # sha256 from `nix-prefetch-url --unpack <url>`.
  unstable = import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6.tar.gz";
    sha256 = "0cggrqwjrvj94v1wdg914z9qcs055ikcm8wygdiv11gxyrvbh59p";
  }) { };
in
{
  nixpkgs.overlays = [ (_: _: { inherit (unstable) nushell neovim pi-coding-agent; }) ];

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

  # The dotfiles mix desktop and server settings, so the server takes only these
  # targets (chezmoi symlink mode: a pull updates existing files, apply adds new ones).
  systemd.user.services.dotfiles-sync = {
    description = "Pull the dotfiles and apply the nvim, pi and nushell configs";
    unitConfig.ConditionUser = "cotrin";
    path = with pkgs; [ chezmoi git ];
    serviceConfig.Type = "oneshot";
    script = ''
      src=$HOME/.local/share/chezmoi
      [ -d "$src/.git" ] || chezmoi init https://github.com/cotrin8672/dotfiles.git
      git -C "$src" pull --ff-only --autostash
      chezmoi apply --force ~/.config/nvim ~/.pi ~/.config/nushell ~/.texresfmt.toml
    '';
  };
  systemd.user.timers.dotfiles-sync = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnStartupSec = "1min";
      OnUnitActiveSec = "1h";
    };
  };
}
