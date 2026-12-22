{
  perSystem =
    { system, pkgs, lib, ... }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        crosspaste = pkgs.appimageTools.wrapType2 {
          pname = "crosspaste";
          version = "2.3.2.2845";

          src = pkgs.fetchurl {
            url = "https://github.com/CrossPaste/crosspaste-desktop/releases/download/2.3.2.2845/crosspaste-2.3.2-2845-amd64.AppImage";
            hash = "sha256-3sLzMfh6OE637a67DKwAosFH0Cu91SmDsKOywiYRVUY=";
          };

          extraPkgs = p: [
            p.wayland
            p.wl-clipboard
            p.libayatana-appindicator
            p.openssl
          ];
        };
      };
    };
}
