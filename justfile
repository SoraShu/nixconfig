set positional-arguments

repo := justfile_directory()
flake := repo
host := `hostname -s`

export NIXCONFIG_REPO := repo
export NIXCONFIG_FLAKE := flake
export NIXCONFIG_HOST := host

# Show available commands.
default:
    @just --list --unsorted

# Display the host inventory without overwriting it.
config:
    @cat "$NIXCONFIG_REPO/config.toml"

# Format Nix files.
fmt:
    nix run --no-update-lock-file "$NIXCONFIG_FLAKE#formatter.$(nix eval --impure --raw --expr 'builtins.currentSystem')" -- "$NIXCONFIG_REPO"

# Check formatting without modifying files.
fmt-check:
    nix run --no-update-lock-file "$NIXCONFIG_FLAKE#formatter.$(nix eval --impure --raw --expr 'builtins.currentSystem')" -- --check "$NIXCONFIG_REPO"

# Evaluate every declared host on every platform; do not build or activate.
check: fmt-check
    bash -n "$NIXCONFIG_REPO/scripts/manage.sh"
    nix flake check --no-build --all-systems --no-update-lock-file "$NIXCONFIG_FLAKE"

# Build the checks for the native platform; do not activate anything.
check-build:
    nix flake check --no-update-lock-file "$NIXCONFIG_FLAKE"

# Update locked inputs explicitly. Optionally name the inputs to update.
update *inputs:
    nix flake update --flake "$NIXCONFIG_FLAKE" "$@"

# Update all locked inputs, then check the configuration for every host.
version-bump: update && check

# Build the selected host's Home Manager and, if configured, Darwin system.
build:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" build

# Build both configurations before applying either; keep HM independent.
switch:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" switch

# Build only the user environment.
home-build *args:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" home-build "$@"

# Apply only the user environment. Pass --backup-extension backup if needed.
home-switch *args:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" home-switch "$@"

# Build only the Darwin system.
darwin-build *args:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" darwin-build "$@"

# Apply only the Darwin system.
darwin-switch *args:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" darwin-switch "$@"

# Read Home Manager news for the selected host.
home-news:
    @bash "$NIXCONFIG_REPO/scripts/manage.sh" home-news
