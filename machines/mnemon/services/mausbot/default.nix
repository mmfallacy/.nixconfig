{ config, ... }:
let
  inherit (config.flake.constants.services) mausbot;
in
{
  flake.nixosMachineModules.mnemon-mausbot =
    { extras, ... }:
    {
      imports = [ extras.microvm.nixosModules.host ];

      assertions = [
        {
          assertion = false;
          message = "Mausbot is retired: Hermes now owns its MAC/IP reservation. Remove mnemon-mausbot from imports.";
        }
      ];

      microvm.vms.${mausbot.name} = {
        autostart = true;
        specialArgs = { inherit extras; };
      };
    };
}
