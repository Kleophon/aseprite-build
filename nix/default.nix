{ stdenv, fetchurl, unzip, lib }:

let
  version = "latest"; # You can pin a specific version here
  baseUrl = "https://github.com/Kleophon/aseprite-build/releases/download";
in

stdenv.mkDerivation {
  pname = "aseprite";
  inherit version;

  src = fetchurl {
    url = "${baseUrl}/${version}/Aseprite-${version}-Linux.zip";
    # Update hash after first build: nix-build will show the correct sha256
    sha256 = lib.fakeHash;
  };

  nativeBuildInputs = [ unzip ];

  unpackPhase = ''unzip -q $src'';

  installPhase = ''
    mkdir -p $out/bin $out/lib/aseprite
    cp -r . $out/lib/aseprite/
    ln -s $out/lib/aseprite/aseprite $out/bin/aseprite
    chmod +x $out/bin/aseprite
  '';

  meta = with lib; {
    description = "Aseprite - Animated sprite editor and pixel art tool";
    homepage = "https://www.aseprite.org/";
    license = licenses.unfree; # Aseprite has its own license
    platforms = [ "x86_64-linux" ];
    maintainers = [ ];
  };
}
