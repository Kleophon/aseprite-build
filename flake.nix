{
  description = "Aseprite pre-compiled binary flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        version = "1.3.17";
        sha256 = "sha256-z2N846S3wnrgmeJhyZi4pwd+7KSZAxmQRIiOre/+cSQ=";
      in
      {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "aseprite";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/Kleophon/aseprite-build/releases/download/v${version}/Aseprite-v${version}-Linux.zip";
            inherit sha256;
          };

          nativeBuildInputs = [
            pkgs.autoPatchelfHook
            pkgs.makeWrapper
            pkgs.unzip
          ];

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

          dontBuild = true;

          unpackPhase = ''
            unzip -q $src
            # List contents to verify structure
            ls -la
          '';

          installPhase = ''
            mkdir -p $out/bin $out/share/aseprite

            # Find and copy the aseprite binary with error checking
            if [ -f aseprite ]; then
              cp aseprite $out/bin/
            elif [ -f */aseprite ]; then
              cp */aseprite $out/bin/
            else
              echo "Error: aseprite binary not found in archive"
              exit 1
            fi

            # Copy supporting files if they exist
            [ -d data ] && cp -r data $out/share/aseprite/
            [ -d lib ] && cp -r lib $out/share/aseprite/

            chmod +x $out/bin/aseprite
          '';

          fixupPhase = ''
            ${pkgs.autoPatchelfHook}/bin/autoPatchelf $out/bin/aseprite
          '';

          meta = {
            description = "Animated sprite editor & pixel art tool";
            homepage = "https://www.aseprite.org/";
            license = pkgs.lib.licenses.unfree;
            platforms = [ "x86_64-linux" ];
            maintainers = [ ];
          };
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/aseprite";
        };
      }
    );
}
