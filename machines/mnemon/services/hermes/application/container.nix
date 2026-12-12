{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config =
    {
      lib,
      pkgs,
      ...
    }:
    let
      podman = lib.getExe pkgs.podman;
      imageMount = "/mnt/hermes-image";
      imageRepository = "localhost/hermes";
      deployedImage = "${imageRepository}:deployed";
    in
    {
      # Match the pinned image's hermes account; its root bootstrap drops to it.
      systemd.tmpfiles.rules = [
        "d /var/lib/hermes 0700 10000 10000 -"
      ];

      virtualisation.oci-containers = {
        backend = "podman";
        containers.hermes = {
          # Keep the image's root/s6 bootstrap; it drops the gateway to hermes.
          image = deployedImage;
          pull = "never";
          environment = {
            TZ = "Asia/Manila";
            HERMES_HOME = "/opt/data";
            HERMES_UID = "10000";
            HERMES_GID = "10000";
            HERMES_DASHBOARD = "0";
            API_SERVER_ENABLED = "false";
          };
          volumes = [ "/var/lib/hermes:/opt/data" ];
          cmd = [
            "gateway"
            "run"
          ];
          extraOptions = [
            "--network=host"
            "--security-opt=no-new-privileges"
            "--memory=1g"
            "--cpus=2"
            "--pids-limit=1024"
            "--stop-timeout=120"
          ];
        };
      };

      systemd.services.podman-hermes = {
        path = [ pkgs.findutils ];
        requires = [ "systemd-tmpfiles-setup.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.RequiresMountsFor = [
          "/var/lib/hermes"
          "/var/lib/containers"
          imageMount
        ];
        preStart = lib.mkBefore ''
          archive="$(find ${imageMount} -maxdepth 1 -name '*.tar' -print -quit)"
          image_tag="$(basename "$archive" .tar)"
          image_ref="${imageRepository}:$image_tag"

          if ${podman} image exists "$image_ref"; then
            echo "Image already loaded: $image_ref"
          else
            echo "Loading image: $image_ref"
            ${podman} load --input "$archive"
          fi

          ${podman} tag "$image_ref" ${lib.escapeShellArg deployedImage}
        '';
        serviceConfig = {
          Restart = lib.mkForce "always";
          RestartSec = 10;
          TimeoutStopSec = lib.mkForce 150;
          UMask = "0077";
        };
      };
    };
}
