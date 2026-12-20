{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    networking.hostName = agentzero.hostname;
    time.timeZone = "Asia/Manila";
    system.stateVersion = "26.05";

    microvm = {
      hypervisor = "qemu";
      vcpu = 2;
      mem = 4096;
      socket = "control.sock";
      shares = [ ];

      volumes = [
        {
          image = "state.img";
          mountPoint = "/var";
          size = 32768;
          fsType = "ext4";
        }
      ];
    };
  };
}
