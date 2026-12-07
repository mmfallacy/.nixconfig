{ config, ... }:
let
  inherit (config.flake.constants.ssh) publicKeys;
in
{
  flake.nuciConfigs.heimdall = {
    uci.rawUci = [
      "uci set dropbear.@dropbear[0].enable='1'"
      "uci set dropbear.@dropbear[0].Port='22'"
      "uci set dropbear.@dropbear[0].PasswordAuth='1'"
      "uci set dropbear.@dropbear[0].RootPasswordAuth='1'"
      "uci set dropbear.@dropbear[0].RootLogin='1'"
      "uci commit dropbear"
    ];

    uci.sshKeys = [
      publicKeys.primary
      publicKeys.minima
    ];
  };
}
