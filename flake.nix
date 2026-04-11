{
  description = "Aseprite pre-compiled binary flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      
      # The hash you provided converted to SRI format
      # If this fails, run: nix-prefetch-url --unpack [URL]
      sha256 = "sha256-z2N846S3wnrgmeJhyZi4pwd+7KSZAxmQRIiOre/+cSQ="; 
      version = "1.3.13"; 
    in
    {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "aseprite";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/Kleophon/aseprite-build/releases/download/v${version}/Aseprite-linux-x64.tar.gz";
          inherit sha256;
        };

        # This prevents Nix from trying to run 'configure' and 'make'
        dontBuild = true;

        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];

        # Required libraries for Aseprite to run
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

        # Tell Nix how to install the files
        installPhase = ''
          mkdir -p $out/bin
          mkdir -p $out/share/aseprite
          
          # Copy all files from the extracted tarball
          cp -r * $out/share/aseprite/
          
          # Create a symlink so 'aseprite' is in the system PATH
          ln -s $out/share/aseprite/aseprite $out/bin/aseprite
        '';

        meta = {
          description = "Animated sprite editor & pixel art tool";
          homepage = "https://www.aseprite.org/";
          mainProgram = "aseprite";
        };
      };

      # This allows you to run 'nix run .'
      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/aseprite";
      };
    };
}
