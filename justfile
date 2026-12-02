default:
    @just --list

# Push Heimdall's declarative OpenWrt configuration.
push-heimdall:
    nix run .#heimdall -- root@192.168.1.1

# Build locally and deploy to Mnemon over SSH.
rebuild-mnemon:
    ssh -t mmfallacy@192.168.20.10 "NH_FLAKE=~/.nixconfig nh os switch"

# Rebuild the current host from this flake.
rebuild:
    nh os switch .
