{ config, ... }:
let
  inherit (config.flake.constants.services) openhab;
  inherit (config.flake.constants.hosts.mnemon.networking) containerNetwork;
in
{
  flake.nixosMachineModules.mnemon-openhab = {
    virtualisation.oci-containers.containers.openhab = {
      hostname = openhab.hostname;
      networks = [ containerNetwork ];
      extraOptions = [
        "--ip=${openhab.ip}"
        "--mac-address=${openhab.mac}"
      ];
    };

    systemd.services.podman-openhab = {
      requires = [
        "container-lan-network.service"
      ];
      after = [
        "container-lan-network.service"
      ];
      partOf = [ "container-lan-network.service" ];
    };
  };
}
