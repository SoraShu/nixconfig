#!/usr/bin/env bash
set -euo pipefail

action=${1:?Usage: manage.sh ACTION [NH_ARGS...]}
shift
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
flake=${NIXCONFIG_FLAKE:-$repo}
host=${NIXCONFIG_HOST:-$(hostname -s)}

case "$action" in
    build|switch|home-build|home-switch|darwin-build|darwin-switch|home-news) ;;
    *) printf 'Unknown action: %s\n' "$action" >&2; exit 1 ;;
esac

if [[ ! $host =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ ]]; then
    printf 'Invalid short hostname: %s\n' "$host" >&2
    exit 1
fi

# Read the evaluated inventory so the commands and flake use the same metadata.
username=$(nix eval --raw --no-update-lock-file "${flake}#lib.username")
deployment=$(nix eval --raw --no-update-lock-file "${flake}#lib.hosts.${host}.deployment")

run_home() {
    local operation=$1
    shift
    nh home "$operation" "$flake" --configuration "${username}@${host}" --no-update-lock-file "$@"
}

run_darwin() {
    local operation=$1
    shift
    nh darwin "$operation" "$flake" --hostname "$host" --no-update-lock-file "$@"
}

case "$action" in
    home-build) run_home build "$@" ;;
    home-switch) run_home switch "$@" ;;
    home-news) home-manager news --flake "${flake}#${username}@${host}" ;;
    darwin-build|darwin-switch)
        if [[ $deployment != darwin ]]; then
            printf '%s has no Darwin system configuration.\n' "$host" >&2
            exit 1
        fi
        run_darwin "${action#darwin-}" "$@"
        ;;
    build|switch)
        if (( $# != 0 )); then
            printf 'Use home-%s or darwin-%s for component-specific nh options.\n' "$action" "$action" >&2
            exit 1
        fi
        run_home build
        if [[ $deployment == darwin ]]; then
            run_darwin build
        fi
        if [[ $action == switch ]]; then
            # These are separate activations, not an atomic transaction.
            if [[ $deployment == darwin ]]; then
                run_darwin switch
            fi
            run_home switch
        fi
        ;;
esac
