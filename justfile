# List recipes
default:
    @just --list

# Rebuild and switch to a host's config (default: this host)
switch host=`hostname`:
    nh os switch . -H {{ host }}

# Build a host's config without switching (default: this host)
build host=`hostname`:
    nh os build . -H {{ host }}

# Remove generations and gcroots, direnv ones included, older than 7 days (keeping the last 3); then garbage-collect
clean:
    nh clean all --keep-since 7d --keep 3

# Format the repo
fmt:
    nix fmt

# Check formatting and evaluate every host
check:
    nix flake check

# Update all flake inputs
update:
    nix flake update

# Build a host's installer into the current directory: <host>.iso for disko hosts, <host>.wsl for WSL hosts
generate host:
    #!/usr/bin/env bash
    set -euo pipefail
    out="{{ invocation_directory() }}/{{ host }}"
    if [ -f hosts/{{ host }}/disko.nix ]; then
        install -m 644 "$(nix build .#{{ host }}-iso --no-link --print-out-paths)"/iso/*.iso "$out.iso"
    elif [ "$(nix eval --json .#nixosConfigurations.{{ host }}.config.wsl.enable)" = true ]; then
        builder="$(nix build .#{{ host }}-wsl --no-link --print-out-paths)"
        tmp="$(mktemp -d)"
        sudo "$builder/bin/build-{{ host }}-wsl" "$tmp/image.wsl"
        install -m 644 "$tmp/image.wsl" "$out.wsl"
        sudo rm -rf -- "$tmp"
    else
        echo "{{ host }} is neither a disko nor a WSL host, so there is nothing to generate" >&2
        exit 1
    fi
