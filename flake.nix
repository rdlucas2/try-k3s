{
  description = "Bare-bones NixOS machine: network access + k3s, ready to run";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, disko }:
  let
    system = "x86_64-linux";
  in {
    nixosConfigurations.bare-k3s = nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        disko.nixosModules.disko
        ./hosts/bare-k3s/disko.nix
        ./hosts/bare-k3s/hardware-configuration.nix
        ./hosts/bare-k3s/configuration.nix
        ./modules/base.nix
        ./modules/networking.nix
        ./modules/k3s.nix
      ];
    };
  };
}
