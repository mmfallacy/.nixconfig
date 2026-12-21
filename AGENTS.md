# .nixconfig homelab

- “Provision”, “add”, “disable” and “continue” mean edit the current phase in this checkout. The user deploys.
- Prefer native settings managed by Nix. Reuse service modules and shared constants instead of patching live state.
- Validate locally. Ask before accessing any host, even for read-only SSH. Permission to inspect never includes remote builds, `nix copy`, UCI changes or deploys.
- If blocked, report the issue and give the user the next command. Leave live checks unchecked until confirmed.
