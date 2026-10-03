# Local launch entrypoint

## Status and ownership

Implemented by executable root `play.sh`.

## Behavior

Runs source through the shared Godot Podman runner, prepared image `localhost/godot-podman:4.7`. Imports only after launch, forwards Godot arguments, accepts `--mute`/`--muted`, and persists saves in the user data directory. `--check` checks runner/image availability without starting a container. Missing images require explicit preparation; no download, export or build occurs automatically.

Playpad discovers the root without starting its runtime. Execution occurs only on a launch request. Paths resolve from the script, independently of the caller’s working directory. No remote push, publication, release export or background prewarming is part of this entrypoint.

## Verification

Shell syntax and non-starting help/preflight paths are checked. Runtime availability is separate from a successful game/desktop visual run.
