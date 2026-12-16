{ lib, ... }:
let
  target = "netbird";
in
{
  perSystem =
    { config, pkgs, ... }:
    let
      app =
        script:
        let
          command = pkgs.writeShellApplication {
            name = "${target}-${baseNameOf script}";
            runtimeInputs = [ pkgs.opentofu ];
            runtimeEnv.NETBIRD_CONFIG = config.packages."${target}-config";
            text = ''
              ${builtins.readFile ./common}
              ${builtins.readFile script}
            '';
          };
        in
        {
          type = "app";
          program = lib.getExe command;
        };
    in
    {
      apps."${target}:lock" = app ./lock;
      apps."${target}:validate" = app ./validate;
      apps."${target}:plan" = app ./plan;
      apps."${target}:apply" = app ./apply;
    };
}
