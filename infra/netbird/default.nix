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
    { system, pkgs, ... }:
    let
      json = inputs.terranix.lib.terranixConfiguration {
        inherit system;
        extraArgs = {
          inherit inputs;
          extras = mkExtras system;
          mylib = config.flake.lib;
        };
        modules = [ config.flake.infrastructureConfig.${target} ];
      };
    in
    {
      packages."${target}-config" = pkgs.linkFarm "${target}-config" {
        ".terraform.lock.hcl" = ./.terraform.lock.hcl;
        "config.tf.json" = json;
      };
    };
}
