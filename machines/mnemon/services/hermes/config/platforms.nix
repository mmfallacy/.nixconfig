{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    # Keep local/Webapp clients; stored messaging tokens must not start adapters.
    custom.hermes.managedSettings.platforms = {
      telegram.enabled = false;
      discord.enabled = false;
      whatsapp.enabled = false;
      whatsapp_cloud.enabled = false;
      slack.enabled = false;
      signal.enabled = false;
      mattermost.enabled = false;
      matrix.enabled = false;
      email.enabled = false;
      sms.enabled = false;
      api_server.enabled = false;
      webhook.enabled = false;
      msgraph_webhook.enabled = false;
      bluebubbles.enabled = false;
      relay.enabled = false;
    };
  };
}
