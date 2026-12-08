{ config, ... }:
let
  inherit (config.flake.constants.hosts.mnemon.networking) containerNetwork;
  forgeBridge = config.flake.constants.hosts.mnemon.networking.bridges.forge;
in
{
  flake.nixosMachineModules.mnemon-hypervisor =
    { pkgs, lib, utils, ... }:
    let
      forgeBridgeDevice = "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${forgeBridge}"}.device";
      createNetwork = pkgs.writeShellApplication {
        name = "create-container-network";
        runtimeInputs = [
          pkgs.iproute2
          pkgs.jq
          pkgs.systemd
          pkgs.podman
        ];
        text = ''
          bridge=$1
          network=$2

          subnet=$(ip -json -4 route show dev "$bridge" scope link proto kernel | jq -er '
            [.[] | select(.dst != "default") | .dst] | unique |
            if length == 1 then .[0]
            else error("Expected exactly one connected IPv4 subnet on the bridge")
            end
          ')

          gateway=$(ip -json -4 route show default dev "$bridge" | jq -er '
            [.[] | .gateway // empty] | unique |
            if length == 1 then .[0]
            else error("Expected exactly one IPv4 gateway on the bridge")
            end
          ')

          dns=$(resolvectl dns "$bridge")
          dns=''${dns//$'\n'/ }
          read -r -a dnsServers <<< "''${dns#*:}"
          if ((''${#dnsServers[@]} == 0)); then
            echo "No upstream DNS servers configured on $bridge" >&2
            exit 1
          fi

          dnsOptions=()
          for server in "''${dnsServers[@]}"; do
            dnsOptions+=(--dns "$server")
          done

          if podman network exists "$network"; then
            podman network rm "$network"
          fi

          podman network create \
            --driver bridge \
            --interface-name "$bridge" \
            --opt mode=unmanaged \
            --ipam-driver host-local \
            --subnet "$subnet" \
            --gateway "$gateway" \
            "''${dnsOptions[@]}" \
            "$network"
        '';
      };
    in
    {
      # Aardvark listens on the host-owned Forge bridge in unmanaged mode.
      networking.firewall.interfaces.${forgeBridge} = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };

      systemd.services.container-lan-network = {
        description = "Attach the shared container network to the Forge bridge";
        requires = [
          forgeBridgeDevice
          "systemd-resolved.service"
        ];
        wants = [ "network-online.target" ];
        after = [
          forgeBridgeDevice
          "network-online.target"
          "systemd-resolved.service"
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${lib.getExe createNetwork} ${forgeBridge} ${containerNetwork}";
          ExecStop = "${lib.getExe pkgs.podman} network rm ${containerNetwork}";
        };
      };
    };
}
