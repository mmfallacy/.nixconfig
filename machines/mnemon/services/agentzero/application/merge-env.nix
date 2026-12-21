{ config, ... }:
let
  inherit (config.flake.constants.services) agentzero;
  credentials = "/run/agentzero-auth/agentzero.env";
  envFile = "/var/lib/agentzero/.env";
in
{
  flake.nixosMachineModules.mnemon-agentzero.microvm.vms.${agentzero.name}.config =
    { lib, pkgs, ... }:
    {
      systemd.services.podman-agentzero = {
        unitConfig.RequiresMountsFor = [ "/run/agentzero-auth" ];
        unitConfig.ConditionFileNotEmpty = credentials;

        # Age owns the keys it supplies. Agent Zero owns everything else.
        preStart = lib.mkOrder 400 ''
          ${pkgs.python3Minimal}/bin/python3 - <<'PY'
          from pathlib import Path
          from tempfile import TemporaryDirectory

          credentials = Path("${credentials}")
          target = Path("${envFile}")

          def key_of(line):
              name, separator, _ = line.partition("=")
              if not separator:
                  return None
              return name.expandtabs().strip().removeprefix("export ").strip()

          managed = {}
          for line in credentials.read_text().splitlines():
              if not line.strip() or line.lstrip().startswith("#"):
                  continue
              key = key_of(line)
              if not key or not key.isascii() or not key.isidentifier() or key in managed:
                  raise SystemExit("Invalid or duplicate Agent Zero credential")
              managed[key] = line.partition("=")[2].strip()

          for key in ("AUTH_LOGIN", "AUTH_PASSWORD"):
              value = managed.get(key, "").partition("#")[0].strip()
              if value in ("", '""', "'''"):
                  raise SystemExit(f"Missing {key}")

          if target.is_symlink() or (target.exists() and not target.is_file()):
              raise SystemExit(f"Expected a regular file at {target}")

          existing = target.read_text().splitlines() if target.exists() else []
          merged = [f"{key}={value}" for key, value in managed.items()]
          merged.extend(line for line in existing if key_of(line) not in managed)

          # Replace the file only after the complete merge is on disk.
          with TemporaryDirectory(dir=target.parent) as directory:
              new = Path(directory) / ".env"
              new.write_text("\n".join(merged) + "\n")
              new.chmod(0o600)
              new.replace(target)
          PY
        '';
      };
    };
}
