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
      executor = rec {
        username = "hermes-exec";
        uid = 10000;
        home = "/var/lib/hermes-execution";
        runtimeDirectory = "/run/user/${toString uid}";
      };
      imageMount = "/mnt/hermes-image/execution";
      podman = lib.getExe pkgs.podman;
      imageRepository = "localhost/hermes-sandbox";
    in
    {
      security.unprivilegedUsernsClone = true;

      users.groups.${executor.username}.gid = executor.uid;
      users.users.${executor.username} = {
        isSystemUser = true;
        inherit (executor) uid home;
        group = executor.username;
        createHome = true;
        linger = true;
        subUidRanges = [
          {
            startUid = 100000;
            count = 65536;
          }
        ];
        subGidRanges = [
          {
            startGid = 100000;
            count = 65536;
          }
        ];
      };

      # symlink to resolve the inconsistency on paths between hermes app container and podman engine outside container in guest
      systemd.tmpfiles.rules = [
        "d ${executor.home} 0700 ${executor.username} ${executor.username} -"
        "d /opt 0755 root root -"
        "L /opt/data - - - - /var/lib/hermes"
      ];

      systemd.slices."user-${toString executor.uid}".sliceConfig.MemoryMax = "2560M";

      systemd.services.hermes-execution = {
        description = "Prepare Hermes's rootless execution engine";
        requires = [
          "systemd-tmpfiles-setup.service"
          "user@${toString executor.uid}.service"
        ];
        after = [
          "systemd-tmpfiles-setup.service"
          "user@${toString executor.uid}.service"
        ];
        path = [
          "/run/wrappers"
          pkgs.systemd
          pkgs.findutils
        ];
        environment = {
          HOME = executor.home;
          XDG_RUNTIME_DIR = executor.runtimeDirectory;
          DBUS_SESSION_BUS_ADDRESS = "unix:path=${executor.runtimeDirectory}/bus";
        };
        unitConfig.RequiresMountsFor = [
          executor.home
          imageMount
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = executor.username;
          Group = executor.username;
        };
        script = ''
          systemctl --user start podman.socket

          archive="$(find ${imageMount} -maxdepth 1 -name '*.tar' -print -quit)"
          image_tag="$(basename "$archive" .tar)"
          image_ref="${imageRepository}:$image_tag"
          if ${podman} image exists "$image_ref"; then
            echo "Execution image already loaded: $image_ref"
          else
            echo "Loading execution image: $image_ref"
            ${podman} load --input "$archive"
          fi
          ${podman} tag "$image_ref" ${imageRepository}:deployed
        '';
      };

      virtualisation.oci-containers.containers.hermes = {
        environment = {
          DOCKER_HOST = "unix:///var/run/docker.sock";
          HERMES_DOCKER_BINARY = "/usr/bin/docker";
        };
        volumes = [
          "${executor.runtimeDirectory}/podman/podman.sock:/var/run/docker.sock"
        ];
      };

      # NOTE: docker exists in the official hermes image. we reuse this as a client instead of layering in podman.
      custom.hermes.managedSettings.terminal = {
        backend = "docker";
        container_persistent = false;
        docker_image = "${imageRepository}:deployed";
        docker_mount_cwd_to_workspace = false;
        docker_volumes = [ ];
        docker_forward_env = [ ];
        docker_shared_container_key = "";
        container_cpu = 1;
        container_memory = 2048;
        container_disk = 0;
        cwd = "/workspace";
      };

      systemd.services.podman-hermes = {
        requires = [ "hermes-execution.service" ];
        after = [ "hermes-execution.service" ];
      };
    };
}
