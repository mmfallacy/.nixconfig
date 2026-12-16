default:
    @just --list

# Push Heimdall's declarative OpenWrt configuration.
push-heimdall:
    nix run .#heimdall -- root@$(nix eval --raw .#constants.hosts.heimdall.ip)

# Build locally and deploy to Mnemon over SSH.
rebuild-mnemon:
    ssh -t mmfallacy@$(nix eval --raw .#constants.hosts.mnemon.ip) "NH_FLAKE=~/.nixconfig nh os switch"

# Preview NetBird changes from Mnemon's checkout.
netbird-plan:
    ssh -t mmfallacy@$(nix eval --raw .#constants.hosts.mnemon.ip) "nix run ~/.nixconfig#netbird:plan"

# Review and approve NetBird changes on Mnemon.
netbird-apply:
    ssh -t mmfallacy@$(nix eval --raw .#constants.hosts.mnemon.ip) "nix run ~/.nixconfig#netbird:apply"

# Rebuild the current host from this flake.
rebuild:
    nh os switch .
