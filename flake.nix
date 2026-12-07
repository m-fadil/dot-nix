{
  description = "NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... } @ inputs:
    let
      system = "x86_64-linux";

      # Satu host = satu folder di ./hosts. `home` default ke
      # pkgs/users/<username>.nix.
      mkSystem = { hostname, username, home ? ./pkgs/users/${username}.nix }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${hostname}/configuration.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.${username} = import home;
            }
          ];
        };
    in {
      nixosConfigurations = {
        server = mkSystem {
          hostname = "server";
          username = "fadil";
        };
      };
    };
}
