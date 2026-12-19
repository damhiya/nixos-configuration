{
  description = "NixOS system configuration";

  nixConfig = {
    substituters = [
      "https://cache.nixos.org/"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:damhiya/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kmonad = {
      url = "github:kmonad/kmonad?dir=nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hhg-overlay = {
      url = "github:damhiya/hhg-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    iosevka-custom.url = "github:damhiya/iosevka-custom";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      kmonad,
      hhg-overlay,
      iosevka-custom,
    }:
    let
      baseModule = {
        imports = [
          home-manager.nixosModules.default
          kmonad.nixosModules.default
        ];
        system.configurationRevision = nixpkgs.lib.mkIf (self ? rev) self.rev;
        nixpkgs = {
          overlays = [
            hhg-overlay.overlays.default
            iosevka-custom.overlays.default
            (import ./scripts/overlay.nix)
            (final: prev: {
              aquamarine = prev.aquamarine.overrideAttrs {
                src = prev.fetchFromGitHub {
                  owner = "hyprwm";
                  repo = "aquamarine";
                  rev = "4caafbdffc1a924806e8760c3060feb862309f5c";
                  hash = "sha256-F8YbTRJrq78IeUVre7FFkgKZTfSP0T1wMLjFT4mrh7E=";
                };
              };

              kime = prev.kime.overrideAttrs (
                finalAttrs: _: {
                  version = "3.2.0";
                  src = prev.fetchFromGitHub {
                    owner = "Riey";
                    repo = "kime";
                    rev = "6d32b1d1374ab633653db561e20b3f1d25c1c339";
                    hash = "sha256-hGQtUAAxWv0qhfd5hA98Bqz6JINITqgLXngN14N62Qs=";
                  };
                  cargoDeps = prev.rustPlatform.fetchCargoVendor {
                    inherit (finalAttrs) pname version src;
                    hash = "sha256-XbFKh+EwvuQvfNxpKtXVWuzpCKJJy+vKAgZRYjSVMvU=";
                  };
                  # This revision already includes the Qt5 fix from Riey/kime#785.
                  patches = [ ];
                }
              );
            })
          ];
          config = {
            allowUnfree = true;
            permittedInsecurePackages = [ ];
          };
        };
      };
    in
    {

      nixosConfigurations.mollusca = nixpkgs.lib.nixosSystem {
        modules = [
          baseModule
          ./hosts/mollusca/configuration.nix
        ];
      };

      packages = iosevka-custom.packages;
    };
}
