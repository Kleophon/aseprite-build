# NixOS Package for Aseprite Build

This directory contains NixOS/Nix package files for using pre-built Aseprite binaries from this repository.

## Usage

### Option 1: Using as an overlay in flake.nix

Add to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    aseprite-build.url = "github:Kleophon/aseprite-build";
  };

  outputs = { self, nixpkgs, aseprite-build }:
    {
      nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          {
            nixpkgs.overlays = [ (import "${aseprite-build}/nix/overlay.nix") ];
          }
          ./configuration.nix
        ];
      };
    };
}
```

Then in your `configuration.nix`:

```nix
environment.systemPackages = with pkgs; [
  aseprite
];
```

### Option 2: Direct import

```nix
let
  aseprite = (import <nixpkgs> {}).callPackage ./nix/default.nix { };
in
  # use aseprite
```

## Getting the correct hash

1. First, try building: `nix-build nix/default.nix`
2. It will fail and show the actual hash
3. Update the `sha256` in `nix/default.nix` with the correct hash
4. Build again

## Updating for new releases

Simply update the `version` variable in `nix/default.nix` to match your latest GitHub release tag.
