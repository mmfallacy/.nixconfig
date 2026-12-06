{
  flake.nixosMachineModules.mnemon-frigate =
    { config, ... }:
    {
      systemd.tmpfiles.rules = [
        "d /var/lib/frigate 0750 root root -"
        "d /var/lib/frigate/config 0750 root root -"
        "d /var/lib/frigate/media 0750 root root -"
      ];

      virtualisation.oci-containers = {
        backend = "podman";
        containers.frigate = {
          # Frigate 0.18.3 standard image, including go2rtc and FFmpeg.
          image = "ghcr.io/blakeblackshear/frigate@sha256:d1a3e0008557bb3f3314d442ecd4ba68e9b16ab7872d64612649f7a6e5156635";
          # noblock.nix manages automatic startup without blocking a system switch.
          autoStart = false;
          environment.TZ = config.time.timeZone;
          extraOptions = [
            "--shm-size=256m"
            "--tmpfs=/tmp/cache:rw,size=256m,mode=1777"
          ];
          volumes = [
            "/var/lib/frigate/config:/config"
            "/var/lib/frigate/media:/media/frigate"
          ];
        };
      };

      systemd.services.podman-frigate = {
        requires = [ "systemd-tmpfiles-setup.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
      };
    };
}
