default:
    @just --list

# Push Heimdall's declarative OpenWrt configuration.
push-heimdall:
    nix run .#heimdall -- root@$(nix eval --raw .#constants.hosts.heimdall.ip)

# Build locally and deploy to Mnemon over SSH.
rebuild-mnemon:
    ssh -t mmfallacy@$(nix eval --raw .#constants.hosts.mnemon.ip) "NH_FLAKE=~/.nixconfig nh os switch"

# Rebuild the current host from this flake.
rebuild:
    nh os switch .
