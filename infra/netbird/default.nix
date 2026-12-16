{
  config,
  inputs,
  mkExtras,
  ...
}:
let
  target = "netbird";
in
{
  perSystem =
    { system, ... }:
    {
      packages."${target}-config" = inputs.terranix.lib.terranixConfiguration {
        inherit system;
        extraArgs = {
          inherit inputs;
          extras = mkExtras system;
          mylib = config.flake.lib;
        };
        modules = [ config.flake.infrastructureConfig.${target} ];
      };
    };
}
