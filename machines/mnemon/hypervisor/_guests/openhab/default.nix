{
  imports = [
    ./admin.nix
    ./networking.nix
  ];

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
      # openHAB 5.2.5-debian stable
      image = "docker.io/openhab/openhab@sha256:78bb11484098841c7a58fe101507b423d007ca0d17623dd2eea8fa26816a0f81";
      autoStart = true;
      extraOptions = [
        "--no-healthcheck"
        "--tz=local"
        # Let the non-root application bind port 80 inside its network namespace.
        "--sysctl=net.ipv4.ip_unprivileged_port_start=80"
      ];
      environment = {
        USER_ID = "9001";
        GROUP_ID = "9001";
        OPENHAB_HTTP_PORT = "80";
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
}
