{
  flake.infrastructureConfig.netbird = {
    terraform.backend.local = { };
    terraform.required_providers.netbird = {
      source = "netbirdio/netbird";
      version = "= 0.0.11";
    };

    provider.netbird.management_url = "https://api.netbird.io";
  };
}
