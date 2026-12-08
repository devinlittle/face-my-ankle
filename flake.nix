{
  inputs = {
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    {
      self,
      nixpkgs-stable,
      nixpkgs-unstable,
      nixos-raspberrypi,
      rust-overlay,
      disko,
      ...
    }@inputs:
    let
      # Architectures you develop ON (your Mac/VM, WSL, desktop)
      devSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllDevSystems = nixpkgs-unstable.lib.genAttrs devSystems;
    in
    {
      nixosConfigurations = {
        ankle = nixpkgs-stable.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            #            nixos-raspberrypi.nixosModules.raspberry-pi-02.base
            #            nixos-raspberrypi.nixosModules.raspberry-pi-02.bluetooth
            #            disko.nixosModules.disko
            #            ./disko.nix
            #./configuration.nix
          ];
        };

        ankle-installer = nixos-raspberrypi.lib.nixosSystem {
          specialArgs = inputs;
          modules = [
            "${nixos-raspberrypi}/modules/installer/sd-card/sd-image-raspberrypi.nix"
            nixos-raspberrypi.nixosModules.raspberry-pi-02.base
            ({ pkgs, ... }: {
              users.users.root.openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAd9VYvW87VL9rQpJBH+nETFHYKFt/tkcsO48N6vasNS openpgp:0xC4CC9852"
              ];

              system.stateVersion = "26.11";
            })
          ];
        };
      };

      devShells = forAllDevSystems (
        system:
        let
          pkgs = import nixpkgs-unstable {
            inherit system;
            overlays = [ (import rust-overlay) ];
          };
          rustToolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
        in
        {
          default = pkgs.mkShell {
            nativeBuildInputs = with pkgs; [
              pkg-config
              clang
              mold
            ];

            buildInputs = with pkgs; [
              bun
              protobuf
              rustToolchain
              openssl
            ];

            env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
              pkgs.stdenv.cc.cc.lib
            ];
          };
        }
      );

      packages.aarch64-linux.ankle-installer =
        self.nixosConfigurations.ankle-installer.config.system.build.sdImage;
    };
}
