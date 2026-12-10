{ config, ... }:
let
  inherit (config.flake.constants.services) openclaw;
in
{
  flake.nixosMachineModules.mnemon-openclaw =
    { extras, ... }:
    {
      imports = [ extras.microvm.nixosModules.host ];

      microvm.vms.${openclaw.name} = {
        autostart = true;
        specialArgs = { inherit extras; };
      };
    };
}
