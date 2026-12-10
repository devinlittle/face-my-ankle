{
  inputs = {
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    crane.url = "github:ipetkov/crane";

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs-unstable,
      nixos-raspberrypi,
      rust-overlay,
      crane,
      ...
    }:
    let
      devSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllDevSystems = nixpkgs-unstable.lib.genAttrs devSystems;
    in
    {

      overlays.default =
        final: prev:
        let
          unstablePkgs = import nixpkgs-unstable {
            localSystem = final.stdenv.buildPlatform.system;
            crossSystem = final.stdenv.hostPlatform.system;
            overlays = [ rust-overlay.overlays.default ];
          };

          rustToolchain = unstablePkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;

          customCraneLib = (crane.mkLib unstablePkgs).overrideToolchain rustToolchain;

          craneLib = customCraneLib.appendCrateRegistries [
            (customCraneLib.registryFromSparse {
              indexUrl = "https://git.home.devinlittle.net/api/packages/devin/cargo/";
              configSha256 = "sha256-BwPtgRANLKfZA2VMFphQixtWeMRtSvJDzQWNvVIhrlQ=";
            })
          ];

          workspaceSrc = unstablePkgs.lib.fileset.toSource {
            root = ./.;
            fileset = unstablePkgs.lib.fileset.unions [
              (craneLib.fileset.commonCargoSources ./.)
              ./.cargo
              ./apps/achilles-api/migrations
              ./apps/achilles-api/.sqlx
            ];
          };

          commonArgs = {
            src = workspaceSrc;
            strictDeps = true;
            nativeBuildInputs = [
              unstablePkgs.pkg-config
              unstablePkgs.protobuf
            ];
            buildInputs = [ unstablePkgs.openssl ];
          };

          cargoArtifacts = craneLib.buildDepsOnly (
            commonArgs
            // {
              pname = "face-my-ankle-deps";
            }
          );

        in
        {
          ankle = unstablePkgs.callPackage ./apps/ankle {
            inherit craneLib commonArgs cargoArtifacts;
          };
          achilles-api = unstablePkgs.callPackage ./apps/achilles-api {
            inherit craneLib commonArgs cargoArtifacts;
          };
          achilles-ui = unstablePkgs.callPackage ./apps/achilles-ui { };
        };

      packages =
        nixpkgs-unstable.lib.recursiveUpdate
          (forAllDevSystems (
            system:
            let
              pkgs = import nixpkgs-unstable {
                inherit system;
                overlays = [ self.overlays.default ];
              };
            in
            {
              inherit (pkgs) ankle achilles-api achilles-ui;
            }
          ))
          {
            aarch64-linux.ankle-installer =
              self.nixosConfigurations.ankle-installer.config.system.build.sdImage;
          };

      nixosConfigurations = {
        ankle = nixos-raspberrypi.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = { inherit self nixos-raspberrypi; };
          modules = [
            nixos-raspberrypi.nixosModules.raspberry-pi-02.base

            {
              nixpkgs.overlays = [ self.overlays.default ];
            }

            ./os
          ];
        };

        ankle-installer = nixos-raspberrypi.lib.nixosSystem {
          specialArgs = { inherit self nixos-raspberrypi; };
          modules = [
            "${nixos-raspberrypi}/modules/installer/sd-card/sd-image-raspberrypi.nix"
            nixos-raspberrypi.nixosModules.raspberry-pi-02.base
            ({ pkgs, ... }: {
              networking.hostName = "";

              networking.networkmanager = {
                enable = true;
              };

              users.users.root = {
                initialPassword = "password";
                openssh.authorizedKeys.keys = [
                  "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAd9VYvW87VL9rQpJBH+nETFHYKFt/tkcsO48N6vasNS openpgp:0xC4CC9852"
                ];

              };
              services.openssh = {
                enable = true;
                settings = {
                  PasswordAuthentication = true;
                  PermitRootLogin = "yes";
                };
              };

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
              sqlx-cli
              protobuf
              bun
              just
            ];

            buildInputs = with pkgs; [
              rustToolchain
              openssl
            ];

            env.LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
              pkgs.stdenv.cc.cc.lib
            ];
          };
        }
      );

    };
}
