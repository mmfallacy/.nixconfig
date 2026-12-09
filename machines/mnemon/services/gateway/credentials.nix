{
  flake.nixosMachineModules.mnemon-gateway =
    { pkgs, ... }:
    let
      encryptedCredentials = ./spaceship.env.age;
    in
    {
      services.caddy.environmentFile = "/run/caddy-spaceship/spaceship.env";

      systemd.services.caddy = {
        requires = [ "gateway-credentials.service" ];
        after = [ "gateway-credentials.service" ];
        restartTriggers = [ encryptedCredentials ];
      };

      systemd.services.gateway-credentials = {
        description = "Decrypt Spaceship credentials for the HTTPS gateway";
        partOf = [ "caddy.service" ];
        path = [
          pkgs.age
          pkgs.coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "root";
          Group = "root";
          RuntimeDirectory = "caddy-spaceship";
          RuntimeDirectoryMode = "0700";
          UMask = "0077";
        };
        script = ''
          set -eu
          temporary=$(mktemp "$RUNTIME_DIRECTORY/.spaceship.env.XXXXXX")
          trap 'rm -f -- "$temporary"' EXIT

          age --decrypt \
            --identity /home/mmfallacy/.ssh/id_ed25519 \
            --output "$temporary" \
            ${encryptedCredentials}

          mv -f -- "$temporary" "$RUNTIME_DIRECTORY/spaceship.env"
        '';
      };
    };
}
