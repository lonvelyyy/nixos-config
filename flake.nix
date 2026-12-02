{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    hermes-agent.url = "github:NousResearch/hermes-agent";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia.url = "github:noctalia-dev/noctalia";
  };

  outputs = inputs@{ nixpkgs, home-manager, noctalia, ... }: {
    nixosConfigurations.um750l = nixpkgs.lib.nixosSystem {
      specialArgs.gatewayMihomo = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.mihomo;
      modules = [
        ./nixos/common.nix
        ./nixos/hosts/um750l/configuration.nix

        home-manager.nixosModules.home-manager

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.extraSpecialArgs = {
            unstable = import inputs.nixpkgs-unstable {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };
          };

          home-manager.sharedModules = [
            noctalia.homeModules.default
            inputs.hermes-agent.homeManagerModules.default
          ];

          home-manager.users.lonvelyyy = import ./home.nix;
        }
      ];
    };
  };
}
