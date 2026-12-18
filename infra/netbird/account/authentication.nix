{
  flake.infrastructureConfig.netbird.resource.netbird_account_settings.main = {
    peer_login_expiration = 30 * 24 * 60 * 60;
    groups_propagation_enabled = false;
  };
}
