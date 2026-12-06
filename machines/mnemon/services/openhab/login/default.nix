{
  flake.nixosMachineModules.mnemon-openhab =
    { pkgs, lib, ... }:
    let
      users = (pkgs.formats.json { }).generate "openhab-users.json" {
        mmfallacy = {
          class = "org.openhab.core.auth.ManagedUser";
          value = {
            name = "mmfallacy";
            passwordHash = "";
            passwordSalt = "";
            roles = [ "administrator" ];
            sessions = [ ];
            apiTokens = [ ];
          };
        };
      };
    in
    {
      # Seed only before the container starts; openHAB owns the writable copy afterward.
      systemd.services.podman-openhab = {
        path = [
          pkgs.age
          pkgs.jq
        ];
        preStart = lib.mkBefore ''
          set -o pipefail
          jsondb=/var/lib/openhab/userdata/jsondb
          if [ ! -e "$jsondb/users.json" ]; then
            install -d -o openhab -g openhab -m 0750 "$jsondb"
            temporaryUsers=$(mktemp "$jsondb/.users.json.XXXXXX")
            trap 'rm -f "$temporaryUsers"' EXIT

            age --decrypt --identity /home/mmfallacy/.ssh/id_ed25519 ${./mmfallacy-pass.age} |
              jq --rawfile credentials /dev/stdin '
                ($credentials | rtrimstr("\n") | split("\n")) as $values |
                if ($values | length) == 2 and all($values[]; length > 0) then
                  .mmfallacy.value.passwordHash = $values[0] |
                  .mmfallacy.value.passwordSalt = $values[1]
                else
                  error("Expected a password hash and salt on separate lines")
                end
              ' \
                ${users} > "$temporaryUsers"

            chown openhab:openhab "$temporaryUsers"
            mv "$temporaryUsers" "$jsondb/users.json"
          fi
        '';
      };
    };
}
