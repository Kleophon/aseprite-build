{
  description = "Aseprite pre-compiled binary flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      
      # Corrected Version from your screenshot
      version = "1.3.17"; 
      
      # To get the SRI hash from your hex string, run:
      # nix hash to-sri --type sha256 cf637ce3a4b7c27ae099e261c998b8a7077eeca479031690c4488eaddefe7124
      sha256 = "sha256-z2N846S3wnrgmeJhyZi4pwd+7KSZAxmQRIiOre/+cSQ="; 
    in
    {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "aseprite";
        inherit version;

        src = pkgs.fetchurl {
          # Changed extension to .zip as per screenshot
          url = "https://github.com/Kleophon/aseprite-build/releases/download/v${version}/Aseprite-v${version}-Linux.zip";
          inherit sha256;
        };

        # We need unzip to extract the src
        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
          pkgs.unzip
        ];

        dontBuild = true;

        buildInputs = with pkgs; [
          stdenv.cc.cc.lib
          libX11
          libXext
          libXcursor
          libXi
          libXinerama
          libXrandr
          libXrender
          libXcomposite
          libXdamage
          fontconfig
          freetype
          libglvnd
        ];

        # Unzip doesn't always create a subfolder, so we use unpackPhase
        unpackPhase = ''
          unzip $src
        '';

        installPhase = ''
          mkdir -p $out/bin
          mkdir -p $out/share/aseprite
          
          # Copy everything extracted into share
          cp -r * $out/share/aseprite/
          
          # Link the binary
          ln -s $out/share/aseprite/aseprite $out/bin/aseprite
        '';
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/aseprite";
      };
    };
}
