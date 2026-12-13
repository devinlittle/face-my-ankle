mod api "apps/achilles-api"
mod ui "apps/achilles-ui"
mod ankle "apps/ankle"

[private]
default: help

# Shows this help message
help:
  @just --list

build-installer:
  time nix build .#ankle-installer

rebuild ip="":
    time nixos-rebuild switch \
    --flake .#ankle \
    --target-host root@{{ip}} \
    --sudo \
    --ask-sudo-password \
    --impure

# Runs a check up
doctor proj="":
    #!/usr/bin/env bash
    set -e

    echo "Running a CheckUp for 'OS'"
    echo
    just os::doctor

