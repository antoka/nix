{
  description = "Adam's NixOS and home-manager configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode = {
      url = "path:./modules/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      mkHost =
        host: extraModules:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./common.nix

            ./modules/truenas-shares.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs; };

              home-manager.users.antoka = import ./home;
            }

            ./hosts/${host}
          ]
          ++ extraModules;
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;

      nixosConfigurations.desktop = mkHost "desktop" [
        ({ pkgs, inputs, ... }: {
          environment.systemPackages = [
            inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
        })
      ];

      nixosConfigurations.laptop = mkHost "laptop" [ ];
    };
}
