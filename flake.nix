{
  description = "NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nix-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pinned ke tag rilis, bukan branch: master bergerak tiap hari dan sering breaking.
    # Bump manual: nix flake lock --override-input dms github:AvengeMedia/DankMaterialShell/v1.6.2
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/v1.6.2";
      inputs.nixpkgs.follows = "nix-unstable";
    };

    # Keduanya WAJIB follows nix-unstable seperti dms — plugin QML yang di-build
    # terhadap quickshell versi lain akan crash saat runtime, bukan gagal saat build.
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nix-unstable";
    };

    # Noctalia v5 native (meson/C++), bukan lagi berbasis quickshell seperti v4 —
    # jadi tidak bentrok dengan programs.quickshell.package milik dms.
    # Masih beta dan bergerak cepat, jadi dipin ke tag seperti dms.
    # Bump: nix flake lock --override-input noctalia github:noctalia-dev/noctalia/<tag>
    # follows nix-unstable karena upstream sendiri build terhadap nixos-unstable
    # (sdbus-cpp_2, tomlplusplus, md4c, stb belum tentu cocok di 26.05).
    noctalia = {
      url = "github:noctalia-dev/noctalia/v5.0.0-beta.6";
      inputs.nixpkgs.follows = "nix-unstable";
    };

    # NectarLink (Android <-> PC). Flake upstream cuma menyediakan paket
    # (buildRustPackage + Qt6), tanpa NixOS module: setup sistemnya ada di
    # pkgs/apps/communication/nectarlink/nixos.nix.
    # Pin ke tag rilis, bukan main, karena main bergerak tiap hari.
    # Bump: nix flake lock --override-input nectarlink github:thtbee/nectarlink/vX.Y.Z
    # follows nix-unstable supaya Qt6/rustc satu set dengan paket lain.
    nectarlink = {
      url = "github:thtbee/nectarlink/v0.1.5";
      inputs.nixpkgs.follows = "nix-unstable";
    };
  };

  outputs = { self, nixpkgs, nix-unstable, home-manager, ... } @ inputs:
    let
      system = "x86_64-linux";

      pkgsUnstable = import nix-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      # Helper function untuk membuat system configuration
      mkSystem = hostname: username: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs pkgsUnstable;
        };
        modules = [
          ./hosts/${hostname}/configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              inherit inputs pkgsUnstable;
            };
            home-manager.users.${username} = import ./pkgs/users/${username}.nix;
          }
        ];
      };
    in {
      nixosConfigurations = {
        # Laptop configuration
        thinkpad = mkSystem "thinkpad" "fadil";

        # Desktop configuration
        # desktop = mkSystem "desktop" "fadil";

        # VM untuk testing
        # vm-test = mkSystem "vm-test" "fadil";
      };
    };
}
