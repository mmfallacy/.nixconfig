{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config = {
    custom.agentzero.managedPlugins = {
      appearance-overhaul.settings.hidden_blocks = [
        "quick-actions"
        "accounts"
        "channels"
        "system"
      ];

      # ACP is always loaded; disable sessions and direct chat through its settings.
      _a0_acp.settings = {
        enabled = false;
        direct_chat = false;
      };
      _a0_connector.enable = false;
      _a2a_chat.enable = false;
      _desktop.enable = false;
      _document_query.enable = false;
      _email_integration.enable = false;
      _kokoro_tts.enable = false;
      _migrate_agents.enable = false;
      _promptinclude.enable = false;
      _telegram_integration.enable = false;
      _time_travel.enable = false;
      _tunnel.enable = false;
      _whatsapp_integration.enable = false;
      _whisper_stt.enable = false;

      _skills.settings.hidden_skills = [
        "acp-agents"
        "host-code-execution"
        "host-computer-use"
        "host-computer-use-linux"
        "host-computer-use-macos"
        "host-computer-use-windows"
        "host-file-editing"
        "a2a-chat"
        "linux-desktop"
        "a0-create-plugin"
        "a0-development"
      ];
    };
  };
}
