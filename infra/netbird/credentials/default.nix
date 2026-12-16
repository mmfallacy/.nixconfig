{
  flake.nixosModules.netbird-infra =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      token = ./token.age;
      cfg = config.custom.system.netbird-infra;
    in
    {
      options.custom.system.netbird-infra = {
        enable = lib.mkEnableOption "NetBird infrastructure";
        user = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "OpenTofu runner.";
        };
      };

      config.assertions = lib.mkIf cfg.enable [
        {
          assertion = cfg.user != null && cfg.user != "";
          message = "custom.system.netbird-infra.user is not set.";
        }
        {
          assertion = builtins.pathExists token;
          message = "No NetBird token found.";
        }
      ];

      config.systemd.services.netbird-infra-credentials = lib.mkIf (cfg.enable) {
        description = "NetBird API credentials";
        wantedBy = [ "multi-user.target" ];
        restartTriggers = [ token ];
        path = [
          pkgs.age
          pkgs.coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = cfg.user;
          RuntimeDirectory = "netbird-infra";
          RuntimeDirectoryMode = "0700";
          UMask = "0077";
        };
        script = ''
          set -eu
          temporary=$(mktemp "$RUNTIME_DIRECTORY/.token.XXXXXX")
          trap 'rm -f -- "$temporary"' EXIT
          age --decrypt --identity "$HOME/.ssh/id_ed25519" ${token} > "$temporary"
          test -s "$temporary"
          mv -f -- "$temporary" "$RUNTIME_DIRECTORY/token"
        '';
      };
    };
}
