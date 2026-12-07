{ config, ... }:
let
  inherit (config.flake.constants.services) frigate;
  inherit (config.flake.constants.hosts.mnemon.networking) containerNetwork;
in
{
  flake.nixosMachineModules.mnemon-frigate = {
    virtualisation.oci-containers.containers.frigate = {
      hostname = frigate.hostname;
      networks = [ containerNetwork ];
      extraOptions = [
        "--ip=${frigate.ip}"
        "--mac-address=${frigate.mac}"
      ];
    };

    systemd.services.podman-frigate = {
      requires = [ "container-lan-network.service" ];
      after = [ "container-lan-network.service" ];
      partOf = [ "container-lan-network.service" ];
    };
  };
}
