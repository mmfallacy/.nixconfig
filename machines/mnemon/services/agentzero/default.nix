{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero =
    { extras, ... }:
    {
      imports = [ extras.microvm.nixosModules.host ];

      microvm.vms.${agentzero.name} = {
        autostart = true;
        specialArgs = { inherit extras; };
      };
    };
}
