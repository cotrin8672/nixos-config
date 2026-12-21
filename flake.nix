{
  # Update: nix flake update && sudo nixos-rebuild switch --flake .
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        # nix-shell -p / <nixpkgs> use the same nixpkgs as the system
        { nix.nixPath = [ "nixpkgs=${nixpkgs}" ]; }
      ];
    };
  };
}
