{
  description = "Mat's NixOS Config";

  inputs = {
    # nixpkgs version
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      overlays = [
        (final: _: {
          unstable = import nixpkgs-unstable {
            inherit (final.stdenv.hostPlatform) system;
            config.allowUnfree = true;
          };
        })
      ];

      mkHost =
        {
          hostname,
          profile ? ./modules/home-manager/workstation,
          nixpkgsInput ? nixpkgs,
        }:
        nixpkgsInput.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            {
              nixpkgs.overlays = overlays;
              nixpkgs.config.allowUnfree = true;
            }
            ./hosts/${hostname}
            home-manager.nixosModules.home-manager
            (
              { config, ... }:
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  extraSpecialArgs = { inherit inputs; };
                  users.${config.myNixosSettings.username} = import profile;
                  backupFileExtension = "backup";
                };
              }
            )
          ];
        };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          pre-commit
          niri
          nixfmt-tree
          deadnix
        ];
      };

      nixosConfigurations = {
        laptop = mkHost { hostname = "laptop"; };
        desktop = mkHost { hostname = "desktop"; };
        nas = mkHost {
          hostname = "nas";
          profile = ./modules/home-manager/core;
        };
        steamdeck = mkHost {
          hostname = "steamdeck";
          nixpkgsInput = nixpkgs-unstable;
        };
      };
    };
}
