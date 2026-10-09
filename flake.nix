{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs = { nixpkgs, ... }: {
    nixosConfigurations.um750l = nixpkgs.lib.nixosSystem {
      modules = [
        ./nixos/common.nix
        ./nixos/hosts/um750l/configuration.nix
      ];
    };
  };
}
