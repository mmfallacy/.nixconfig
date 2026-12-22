top: {
  flake.nixosModules.crosspaste =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.custom.system.crosspaste;
      interface = "enp1s0";
      enabled = lib.any (user: user.custom.home.crosspaste.enable) (lib.attrValues config.hjem.users);
    in
    {
      options.custom.system.crosspaste = {
        settings = lib.mkOption {
          description = "CrossPaste appConfig.json settings.";
          default = { };
          type = lib.types.attrsOf (pkgs.formats.json { }).type;
        };
      };

      config = lib.mkIf enabled {
        custom.system.crosspaste.settings = lib.mapAttrs (_: lib.mkDefault) {
          language = "en";
          port = 13129;
          useNetworkInterfaces = builtins.toJSON [ interface ];
          enableDiscovery = true;
          enableEncryptSync = true;
          enableSyncText = true;
          enableSyncImage = true;
          enableSyncFile = false;
          enableMcpServer = false;
          enableDebugMode = false;
          enableAutoStartUp = false;
        };

        networking.firewall.interfaces.${interface} = {
          allowedTCPPorts = [ cfg.settings.port ];
          allowedUDPPorts = lib.optional cfg.settings.enableDiscovery 5353;
        };
      };
    };

  flake.hjemModules.crosspaste =
    {
      config,
      osConfig,
      lib,
      pkgs,
      extras,
      ...
    }:
    {
      options.custom.home.crosspaste.enable = lib.mkEnableOption "CrossPaste clipboard sync";

      config = lib.mkIf config.custom.home.crosspaste.enable {
        packages = [ extras.mypkgs.crosspaste ];

        systemd.services.crosspaste = {
          description = "CrossPaste clipboard sync";
          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          serviceConfig = {
            ExecStart = "${extras.mypkgs.crosspaste}/bin/crosspaste";
            Restart = "on-failure";
            RestartSec = 3;
          };
        };

        files.".local/share/.crosspaste/appConfig.json" = {
          type = "copy";
          permissions = "600";
          clobber = false;
          generator = (pkgs.formats.json { }).generate "appConfig.json";
          value = osConfig.custom.system.crosspaste.settings;
        };
      };
    };
}
