{ lib, ... }: {
  flake.infrastructureConfig.netbird = {
    data.netbird_account_settings.current = { };

    import = [
      {
        to = "netbird_account_settings.main";
        id = "\${data.netbird_account_settings.current.id}";
      }
    ];

    resource.netbird_account_settings.main = lib.mapAttrs (_: lib.mkDefault) {
      # Enrollment
      user_approval_required = true;
      peer_approval_enabled = false;

      # Authentication
      peer_login_expiration = 86400;
      peer_login_expiration_enabled = true;
      peer_inactivity_expiration = 600;
      peer_inactivity_expiration_enabled = false;

      # User permissions and groups
      regular_users_view_blocked = true;
      groups_propagation_enabled = true;
      jwt_groups_enabled = false;
      jwt_groups_claim_name = "";
      jwt_allow_groups = [ ];

      # Networking
      dns_domain = "";
      network_range = "100.118.0.0/16";
      lazy_connection_enabled = true;
      routing_peer_dns_resolution_enabled = true;

      # Peer exposure
      peer_expose_enabled = false;
      peer_expose_groups = null;

      # Observability
      network_traffic_logs_enabled = false;
      network_traffic_logs_groups = null;
      network_traffic_packet_counter_enabled = false;

      # Updates
      auto_update_version = "disabled";
    };
  };
}
