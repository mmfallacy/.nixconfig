{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot =
    { extras, ... }:
    {
      imports = [ extras.microvm.nixosModules.host ];

      microvm.vms.${mausbot.name} = {
        autostart = true;
        specialArgs = { inherit extras; };
      };
    };
}
