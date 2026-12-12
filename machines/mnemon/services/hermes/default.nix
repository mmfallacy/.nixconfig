{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes =
    { extras, ... }:
    {
      imports = [ extras.microvm.nixosModules.host ];

      microvm.vms.${hermes.name} = {
        autostart = true;
        specialArgs = { inherit extras; };
      };
    };
}
