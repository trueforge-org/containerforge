# bitcoind: result (unfixable)

- App: bitcoind
- Target folder: apps/bitcoind/
- PR: https://github.com/trueforge-org/containerforge/pull/5276
- Branch: port/bitcoind (worktree /workspaces/containers/.worktrees/bitcoind)
- Status: unfixable
- Active seconds: 763
- Rounds: 10 of 10

## Last failing step

- Step: 2. Build
- Command: `docker buildx bake --builder drafts-to-apps-bitcoind --set image-local.platform=linux/amd64 --set image-local.labels.org.trueforge.drafts-to-apps=bitcoind image-local`
- First error lines:
  ```
  ERROR: failed to solve: process "/bin/bash -o pipefail -c set -eux; ... tar -xzf "${FILE}" -C /app --strip-components=1; ..." did not complete successfully: exit code: 2
  #7 23.86 tar: share/man/man1/bitcoin-cli.1: Cannot open: Function not implemented
  #7 23.86 tar: share/rpcauth: Cannot mkdir: Function not implemented
  #7 23.86 tar: Exiting with failure status due to previous errors
  ```

## What was done

- `5df7d8342 feat(bitcoind): move draft to apps`
- `4690ee3db feat(bitcoind): add container files`

The worktree had no uncommitted changes at wrap-up, and the branch matched origin/port/bitcoind (4690ee3db), so nothing was committed or pushed in the wrap-up step.

## What looks wrong

- The tarball extraction into `/app` fails on `share/` entries with ENOSYS ("Function not implemented") on open and mkdir. The `bin/` extraction did not show errors in the log tail. The Dockerfile itself (checksum check, then tar) was not the failing part.
- The failure is in the build environment, not in the bitcoind content.

## Suspected cause and next steps

- Suspected cause (UNVERIFIED): the `drafts-to-apps-bitcoind` buildx builder (its own buildkit container) does not support some filesystem syscall or overlay behaviour that tar uses for `share/` paths. Check the builder's runtime and seccomp/overlay settings, and whether the same tar step works with the default builder or another architecture.
- Next steps: rebuild with a different builder or runtime. Confirm the tarball layout (`tar tzf`) and that `/app/bin/bitcoind` and `/app/bin/bitcoin-cli` exist. Then run the probe and test steps from plan.md section 11.

## Open / UNVERIFIED points (from plan.md)

- Tarball layout is UNVERIFIED until a build extracts it (`bin/`, `libexec/`, `share/`).
- `ldd /app/bin/bitcoind` completeness is UNVERIFIED (the glibc runtime expectation).
- Readiness log strings are UNVERIFIED.
- `SHA256SUMS.asc` builder-key verification was not done (optional hardening).
- `COPYING` is fetched from the source tag, and the tarball's own third-party notices are UNVERIFIED.
- arm64 build (`image-all`) not tested.
- Behaviour offline and full initial block download not tested.
- `-nodebuglogfile` not decided.
- Datadir migration (UID 568 `chown`) untested.
