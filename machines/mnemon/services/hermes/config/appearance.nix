{ config, ... }:
let
  inherit (config.flake.constants.services) hermes;
in
{
  flake.nixosMachineModules.mnemon-hermes.microvm.vms.${hermes.name}.config = {
    custom.hermes.managedSettings.display.resume_last_session = true;

    custom.hermes.uiPreferences = {
      "hermes.desktop.agentShell.v1" = "true";
      "hermes-desktop-mode-v1" = "dark";
      "hermes-desktop-theme-v2" = "catppuccin";
      "hermes.desktop.portalAccent.v1" = "pink";
      "hermes.desktop.portalSidebarStyle.v1" = "slim";
    };
  };
}
