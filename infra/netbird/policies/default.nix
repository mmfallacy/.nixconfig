{
  flake.infrastructureConfig.netbird = {
    data.netbird_policy.default.name = "Default";

    import = [
      {
        to = "netbird_policy.default";
        id = "\${data.netbird_policy.default.id}";
      }
    ];

    resource.netbird_policy.default = {
      name = "Default";
      enabled = false;

      # Preserve the built-in policy's rules when disabling it.
      lifecycle = {
        prevent_destroy = true;
        ignore_changes = [
          "description"
          "rule"
          "source_posture_checks"
        ];
      };
    };
  };
}
