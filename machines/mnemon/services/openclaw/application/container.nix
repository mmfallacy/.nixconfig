{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config =
    {
      lib,
      pkgs,
      ...
    }:
    let
      podman = lib.getExe pkgs.podman;
      imageMount = "/mnt/openclaw-image";
      imageRepository = "localhost/openclaw";
      deployedImage = "${imageRepository}:deployed";
    in
    {
      users.groups.openclaw.gid = 1000;
      users.users.openclaw = {
        isSystemUser = true;
        uid = 1000;
        group = "openclaw";
        home = "/var/lib/openclaw";
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/openclaw 0700 openclaw openclaw -"
      ];

      virtualisation.oci-containers = {
        backend = "podman";
        containers.openclaw = {
          image = deployedImage;
          pull = "never";
          user = "1000:1000";
          environment = {
            HOME = "/home/node";
            TZ = "Asia/Manila";
          };
          environmentFiles = [ "/var/lib/openclaw-secrets/gateway.env" ];
          volumes = [
            "/var/lib/openclaw:/home/node"
          ];
          cmd = [
            "node"
            "openclaw.mjs"
            "gateway"
            "run"
          ];
          extraOptions = [
            "--network=host"
            "--cap-drop=ALL"
            "--security-opt=no-new-privileges"
            "--memory=3g"
            "--cpus=2"
            "--pids-limit=1024"
            "--stop-timeout=120"
          ];
        };
      };

      systemd.services.podman-openclaw = {
        path = [ pkgs.findutils ];
        requires = [
          "systemd-tmpfiles-setup.service"
          "openclaw-auth.service"
        ];
        after = [
          "systemd-tmpfiles-setup.service"
          "openclaw-auth.service"
        ];
        unitConfig.RequiresMountsFor = [
          "/var/lib/openclaw"
          "/var/lib/openclaw-secrets"
          "/var/lib/containers"
          imageMount
        ];
        preStart = lib.mkBefore ''
          if [ ! -s /var/lib/openclaw-secrets/gateway.env ]; then
            echo "Provision /var/lib/openclaw-secrets/gateway.env before starting OpenClaw" >&2
            exit 1
          fi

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
