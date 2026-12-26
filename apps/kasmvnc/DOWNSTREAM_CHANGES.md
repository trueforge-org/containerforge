# Downstream changes

## Login only when a password is set

An empty `PASSWORD` no longer turns the login on. Before, it did, and no login was accepted. The image also has a new healthcheck command, `/usr/local/bin/kasmvnc-check-login`: the web page must open without a password, and only with the login when `PASSWORD` is set.

Every container below needs the new base image digest, this command under `healthCommands` in `healthchecks.yaml`, and a `ci/password.yaml` scenario that sets `PASSWORD`.

| Downstream container | Required change | Base-image version |
| --- | --- | --- |
| `apps/bitcoinwalletgui` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/chromium` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/cura-novnc` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/fmd2-wine` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/freecad-desktop-g3` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/freetube` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/gridcoinwalletgui` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/mediaelch` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/obs-ndi` | New digest, `healthCommands` and `ci/password.yaml`. Remove the `http` probe on port 3000, which fails when a password is set, and the lines in `start.sh` that unset an empty `PASSWORD`. | 1.5.2 |
| `apps/openaudible` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/opengl-desktop-g3` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/prusaslicer-novnc` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/series-troxide` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/steamos` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
| `apps/tinymediamanager` | New digest, `healthCommands` and `ci/password.yaml`. | 1.5.2 |
