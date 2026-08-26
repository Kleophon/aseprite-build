# NixOS overlay for aseprite-build
# Add to your flake.nix or configuration.nix:
# 
# overlays = [ (import ./nix/overlay.nix) ];
#

final: prev: {
  aseprite = final.callPackage ./default.nix { };
}
