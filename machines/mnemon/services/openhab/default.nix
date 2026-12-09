{
  flake.nixosMachineModules.mnemon-openhab = {
    users.groups.openhab.gid = 9001;
    users.users.openhab = {
      isSystemUser = true;
      uid = 9001;
      group = "openhab";
      home = "/var/lib/openhab";
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/openhab 0750 openhab openhab -"
      "d /var/lib/openhab/conf 0750 openhab openhab -"
      "d /var/lib/openhab/userdata 0750 openhab openhab -"
      "d /var/lib/openhab/addons 0750 openhab openhab -"
    ];

    virtualisation.oci-containers = {
      backend = "podman";
      containers.openhab = {
        autoStart = true;
        extraOptions = [
          "--no-healthcheck"
          "--tz=local"
        ];
        environment = {
          USER_ID = "9001";
          GROUP_ID = "9001";
        };
        volumes = [
          "/var/lib/openhab/conf:/openhab/conf"
          "/var/lib/openhab/userdata:/openhab/userdata"
          "/var/lib/openhab/addons:/openhab/addons"
        ];
      };
    };

    systemd.services.podman-openhab = {
      requires = [ "systemd-tmpfiles-setup.service" ];
      after = [ "systemd-tmpfiles-setup.service" ];
    };
  };
}
