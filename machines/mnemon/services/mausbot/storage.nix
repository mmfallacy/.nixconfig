{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot.microvm.vms.${mausbot.name}.config = {
    # Relative images live in /var/lib/microvms/mausbot and survive VM updates.
    # Only /var is persistent; the guest's root filesystem remains ephemeral.
    microvm.volumes = [
      {
        image = "state.img";
        mountPoint = "/var";
        size = 32768;
        fsType = "ext4";
      }
    ];
  };
}
