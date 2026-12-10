{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw.microvm.vms.${openclaw.name}.config = {
    networking.hostName = openclaw.hostname;
    time.timeZone = "Asia/Manila";
    system.stateVersion = "26.05";

    microvm = {
      hypervisor = "qemu";
      vcpu = 2;
      mem = 4096;
      socket = "control.sock";

      # Embed the store; grant no access to host directories.
      shares = [ ];

      # /var/lib/microvms/openclaw/state.img on Mnemon. Retain on retirement.
      # Root is ephemeral; /var (including SSH identity) survives rebuilds.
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
