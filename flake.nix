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
        # Use the hash from your screenshot: cf637ce3...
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

          unpackPhase = "unzip -q $src";

          installPhase = ''
            mkdir -p $out/bin $out/share/aseprite
            
            # Use the logic from your previous working attempt
            if [ -f aseprite ]; then
              cp aseprite $out/share/aseprite/
            elif [ -f */aseprite ]; then
              cp */aseprite $out/share/aseprite/
            fi

            [ -d data ] && cp -r data $out/share/aseprite/
            [ -d lib ] && cp -r lib $out/share/aseprite/

            makeWrapper $out/share/aseprite/aseprite $out/bin/aseprite \
              --set ASEPRITE_DATA_PATH "$out/share/aseprite/data"
          '';

          meta = {
            description = "Aseprite";
            license = pkgs.lib.licenses.unfree;
            platforms = [ "x86_64-linux" ];
          };
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/aseprite";
        };
      }
    );
}
