{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia.url = "github:noctalia-dev/noctalia";
  };

  outputs = { nixpkgs, home-manager, noctalia, ... }: {
    nixosConfigurations.um750l = nixpkgs.lib.nixosSystem {
      modules = [
        ./nixos/common.nix
        ./nixos/hosts/um750l/configuration.nix

        home-manager.nixosModules.home-manager

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.sharedModules = [
            noctalia.homeModules.default
          ];

          home-manager.users.lonvelyyy = import ./home.nix;
        }
      ];
    };
  };
}
