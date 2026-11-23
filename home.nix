{ ... }:

{
  home.username = "nixos";
  home.homeDirectory = "/home/nixos";

  programs.git = {
    enable = true;
  };

  programs.gh = {
    enable = true;

    settings = {
      git_protocol = "ssh";
    };
  };

  programs.nushell = {
    enable = true;
    settings.show_banner = false;
  };

  programs.neovim.enable = true;
  programs.codex.enable = true;
  home.stateVersion = "26.05";
}
