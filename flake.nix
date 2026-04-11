outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        version = "1.3.17";
        # Note: Ensure this hash matches the .zip file specifically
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
          '';

          installPhase = ''
            mkdir -p $out/bin $out/share/aseprite

            # Move binary to share first to keep it near its data
            if [ -f aseprite ]; then
              cp aseprite $out/share/aseprite/
            elif [ -f */aseprite ]; then
              cp */aseprite $out/share/aseprite/
            else
              echo "Error: aseprite binary not found"
              exit 1
            fi

            # Copy data folder
            [ -d data ] && cp -r data $out/share/aseprite/
            [ -d lib ] && cp -r lib $out/share/aseprite/

            # Create a wrapper in bin that points to the share folder
            makeWrapper $out/share/aseprite/aseprite $out/bin/aseprite \
              --set ASEPRITE_DATA_PATH "$out/share/aseprite/data"
            
            chmod +x $out/bin/aseprite
          '';

          meta = {
            description = "Animated sprite editor & pixel art tool";
            homepage = "https://www.aseprite.org/";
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
