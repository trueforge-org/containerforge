# Drafts to apps: conversion workflow

A plan for future Workflow runs that turn every draft under `drafts/` into a built, running and tested image under `apps/<app>/`, with one pull request per container. The 5-container pilot has been run (see [Current status](#current-status)); the full rolling run has not.

The workflow script, the helper that builds its arguments and the Docker restore script are in [`drafts-to-apps/`](drafts-to-apps/README.md).

## Goal

`drafts/<registry>/<difficulty>/<folder>/` holds 678 draft folders (662 rows are built, see Current status) (199 `easy`, 232 `medium`, 244 `hard`, 3 `very-hard`). Each has `draft.md`, `plan.md`, `context/`, usually `urls.txt`, and (for 673 of them) first, untested container files written in an earlier pass. The workflow takes each draft through these steps:

1. **Prepare** (once, before the first run): build the work list, settle every target name and clash.
2. Open a draft PR and move the folder to `apps/<app>/`.
   - **Stage zero:** wait for the CI of that first PR, read it with Haiku, and when it built, ran and passed its tests, finish the PR at once (see [Stage zero and existing PRs](#stage-zero-and-existing-prs)). Steps 3 and 4 only happen when it did not.
3. Update the container files to match the existing `plan.md` (Sonnet). The plans are used as they are: there is no plan-check stage.
4. Build, run and test the image, with a fix loop run by the script (Haiku reports, Sonnet fixes).
5. Push as it goes. Check CI between containers, and mark the PR ready for review when CI is green.
6. Clean up after itself, so that only the Ubuntu base image layers are left in Docker, without touching anything the devcontainer uses (see [Clean-up](#clean-up)).

At most 12 containers are in progress at any time. As soon as one is finished, the next one from the work list is started (see [Rolling window](#rolling-window)).

## Rules that apply to every step

Agents do not read the rules files again themselves. `CLAUDE.md` and `AGENTS.md` are loaded into every agent automatically, and the files in [`.github/instructions/`](../.github/instructions/) load from `.claude/rules/` as soon as an agent works on a matching path. Reading them again costs about 7k tokens per agent for nothing. Prompts only name the specific rule a stage needs. The rules themselves still apply in full, in particular [`build-test-protocol.instructions.md`](../.github/instructions/build-test-protocol.instructions.md) for the build, run and test loop, the 10-round limit, log success criteria and the database exception.

**Use Haiku wherever feasible.** Every stage that does not need real reasoning goes to a Haiku agent: setup, build and test runs, log summaries, CI checks and polling, clean-up, bookkeeping, progress files, `result.md`, PR body updates, and removing the draft notes. Sonnet is only for implementing the container files and for fixing failures, where judgement about the cause is needed. When in doubt, try Haiku first and escalate to Sonnet only if its result is wrong or it fails. Agents named in the table below keep their model unless this rule says otherwise.

Do not copy `LICENSE`, `NOTICE`, README or other legal/documentation files into the images, and do not test for them in `container-test.yaml`, unless the container needs them to run. Upstream legal requirements are ignored. This is an operator decision and overrides the licence line in `dockerfile.instructions.md`. The `LICENSE` label in `docker-bake.hcl` stays.

Ignore `porting/`. Never weaken a test assertion to make it pass. Never force-push and never amend a pushed commit.

## Current status

Pilot run (2026-12-01): `adminer`, `amcrest2mqtt`, `androiddebugbridge`, `anki-sync-server` and `answer` all went green locally and in CI and were marked ready (PRs #5264 to #5268), in about 25 minutes of wall time with all five building in parallel. Findings that changed the plan:

- **Builds run in parallel**, each container with its own builder `drafts-to-apps-<app>` (not one shared builder). Clean-up removes only that builder.
- **CI is polled continuously** next to the builds. The first pilot script polled only after all builds finished, and PRs waited 10 to 30 minutes for nothing.
- The `tar` `ENOSYS` errors came from building `linux/amd64` on this arm64 host under QEMU emulation. Local builds are now native, see [Local builds are native](#local-builds-are-native).
- Clean-up found images by label only. Images without the label, and stray containers started by test tools, can be left behind: also match `<app>:<version>`.
- Progress files were pushed straight to `main` by an agent, which the workflow flagged as a CI bypass. Decide whether progress should go through a PR.
- First rolling run (60 easy rows): `apache-webdav` merged; `bitcoind` was abandoned as `unfixable` after 10 emulation-related rounds (PR #5276, to be reopened by the retest). `appdaemon`, `arksurvivalevolved`, `avm-exporter`, `chowdown`, `chronograf` and `cloudflared` were in progress and are re-run natively.
- The rolling-window script is `drafts-to-apps-rolling.js` in the session's workflow scripts folder. It was relaunched on 2026-12-01 with window 12, the remote amd64 daemon and the tunnel, with `appdaemon`, `arksurvivalevolved`, `avm-exporter`, `bitcoind` (PR #5276 reopened), `chowdown`, `chronograf` and `cloudflared` as retests, followed by the remaining easy rows from `cyberchef`.
- The harness can end a session (rebuilding the container and stopping the run) and the permission classifier can block a launch with a transient error; both mean the run has to be relaunched by hand.

Findings from the read-only check of the 678 plans, before the pilot:

- 199 `easy`, 232 `medium`, 244 `hard`, 3 `very-hard`. No target exists in `apps/` yet.
- `Role:` is not used (see Prepare). 29 plans have no parseable `Role:` header, which does not matter.
- 7 plans have a target that differs from their folder name, and 8 targets are named by more than one draft. One plan header reads literally `apps/<app>/` (authentik), so its target must be set by hand. Prepare settles these multi-target rows.
- The devcontainer sees 6 CPUs from the Docker Desktop VM (4 agent slots); the operator raises that to 12 in Docker Desktop (Settings, Resources), which makes it 10 agent slots. Docker work runs on the remote amd64 daemon.

Operator decisions and prerequisites (status as of 2026-12-01):

1. `gh auth login`: done (logged in as Crow-Control).
2. `drafts/worklist.tsv`: written by Prepare, 662 rows (196 easy, 227 medium, 236 hard, 3 very-hard), still to be committed to `main`.
3. CLA: signed by the operator.
4. Pushing branches and opening PRs: approved, starting with the 5-container pilot.
5. Open questions: answered in [section 9](#9-decisions-and-open-questions).

## 1. Prepare: work list and order

Prepare runs once, before the first run, and its result is reviewed by the operator before any branch or PR is made. It may be a small Workflow run of its own or done by hand.

Build the list from every folder that has a `plan.md`:

```sh
find drafts -name plan.md -printf '%h\n'
```

Sort it in this order:

1. **Difficulty**, taken from the folder path: `easy`, then `medium`, then `hard`, then `very-hard`. All easy drafts across all registries come before the first medium one.
2. **Registry** folder name, then **folder** name, alphabetically.

The `Role:` field in the `plan.md` header (`main`, `sidecar`, `draft`) is not used. It neither decides the order nor whether a draft is built.

No draft builds `FROM` another draft. They only use existing images (`ubuntu`, `python`, `steamcmd`, `nginx`, `kasmvnc`, `java*`), so the order does not depend on unmerged PRs.

### Settle every target before any setup

The target name decides the branch (`port/<app>`), the folder and the PR title, so it must be final before setup. Prepare settles it for every row:

- **Several targets in one folder.** For example `jupyter` (7 images), the authentik outposts, and `kitchenowl` with `kitchenowl-web`. Each target gets its own row and its own PR. The first target's row gets the `git mv`. The other rows copy only the files they need from the draft folder.
- **Target clashes.** Decided by the operator: every row whose target name is shared by more than one draft, or that already exists under `apps/` on `main`, is left out of `worklist.tsv` entirely (not even one of them is built). Never overwrite an existing `apps/<app>/`. Targets follow the name in `plan.md` (with `hassconfigurator` → `hass-configurator` and `freecad-desktop-g3` → `freecad`).

Save the result to `drafts/worklist.tsv` with the columns `folder`, `difficulty`, `target`, `primary` (`yes` for the row that does the `git mv`), `status`, `pr`, `rounds`, `notes`. Commit it to `main`. The order is then fixed and can be reviewed.

### Already done

Before a row enters the window, skip it when:

- its `status` is already final (`ready`, `unfixable`, `timed-out` or `skipped`),
- an open or merged PR already exists for `port/<target>` (record the PR number and carry on from its state),
- `apps/<target>/` exists on `main` and the folder is gone from `drafts/`,
- its draft folder has a `result.md` (see [Time limit](#time-limit)).

With these checks, a run that stopped part-way can be restarted, and a new run never redoes work.

## 2. Models and their jobs

| Stage | Model | Reads | Writes | Must not |
| --- | --- | --- | --- | --- |
| Setup | Haiku | the work-list row, the PR template | branch, worktree, `git mv`, draft PR | Change any file content |
| Implement | Haiku for `easy`, Sonnet for `medium`, `hard` and `very-hard` | `plan.md`, `context/*` when the plan is unclear or wrong, a close sibling under `apps/` | `Dockerfile`, `docker-bake.hcl`, `settings.yaml`, `container-test.yaml`, `start.sh`, `defaults/`, `root/`, `etc/` and so on | Edit `draft.md` |
| Build and test | Haiku (`agentType: 'haiku-triage'`), started by the script | the app folder | nothing | Fix anything |
| Fix | Haiku for the first round (Sonnet if the implement step was Haiku), Sonnet from round 2, a new agent for each round, started by the script. A Haiku fix that is unsure says so and escalates | the Haiku summary, `git log` of the branch, the files it needs | the smallest fix inside `apps/<app>/` | Weaken a test |
| CI check, clean-up, progress | Haiku | `gh` output, Docker state | PR state, `drafts/progress.md`, `result.md` | Fix anything |

Every agent returns a small fixed-format result (the `schema` option), never free text or logs. Every agent that works on a container also returns `startedAt` and `endedAt` from `date +%s`, because the script itself cannot read the clock (see [Time limit](#time-limit)).

### Implement: update the files

Sonnet brings every file except `draft.md` in line with `plan.md`, commits `feat(<app>): add container files` and pushes. It does not build or test. The script does that next.

The plans are not checked by a separate stage. When `plan.md` is unclear, or contradicts `context/` or a sibling app, Sonnet follows the sources, does not edit `plan.md`, and notes the difference in the PR body.

### Local builds are native

Images must build for **both** `linux/amd64` and `linux/arm64`, but local runs build and test **only the Docker daemon's native platform**. The devcontainer is arm64, but builds run on a dedicated remote amd64 daemon (see [Remote Docker daemon](#remote-docker-daemon)), so the native platform is `linux/amd64` and arm64 is covered by CI. CI builds and tests both architectures and is the gate for the other one. The pilot and the first rolling run built `linux/amd64` on this arm64 host, so every `RUN` step ran under QEMU emulation. Emulation does not implement every syscall, so `tar` failed with "Function not implemented" (`ENOSYS`) when extracting archives with xattrs, ACLs or timestamps. Agents worked around that in the images (Python `tarfile`, `--no-xattrs`, `--no-acls`, flattened archive paths), which was wrong: the original commands pass on native runners. Rules:

- Local builds use `<native>` from `docker info --format '{{.Architecture}}'` of the daemon in use (`x86_64` is `linux/amd64`, `aarch64` is `linux/arm64`), never from the devcontainer's own `uname -m`. `ENOSYS` or "Function not implemented" on a native build is reported as an environment problem and is not worked around in the image.
- Fix agents must not add emulation-only workarounds to an image.
- Containers that ran under emulation are re-run with the `retest` stage: a Sonnet agent reverts fix commits that only dodge emulation errors, the round counter resets, and the native loop starts again. A closed PR is reopened and its `result.md` removed.
- `amcrest2mqtt` (#5266) and `answer` (#5268) were merged with such workarounds. They need follow-up PRs that revert them and check the native arm64 build.

### Remote Docker daemon

All Docker work runs on a dedicated amd64 host over SSH, through a Docker context, and not on the devcontainer's daemon:

- Host: `root@192.168.20.21:2222` (32 CPUs, amd64, empty daemon at the start). SSH alias `docker-remote`, context `remote` created with `docker context create remote --docker "host=ssh://docker-remote"`, and made the default with `docker context use remote`.
- The SSH key is kept in `/config/.claude/ssh/`, which survives container rebuilds. After a rebuild run `/config/.claude/ssh/restore.sh`, then recreate the context. The public key must be in the host's `/root/.ssh/authorized_keys`.
- The baseline of existing images, containers and volumes is saved in `/config/.claude/drafts-to-apps-state/` (persistent), and the Ubuntu base image `ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295...` is pulled once on the remote daemon and protected like the rest.
- **All Docker commands go through one SSH tunnel** to a local Unix socket: `ssh -f -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=20 -L /config/.claude/ssh/docker.sock:/var/run/docker.sock docker-remote`, and every `docker`, `docker buildx` and `forgetool` command is prefixed with `DOCKER_HOST=unix:///config/.claude/ssh/docker.sock`. The default `ssh://` `DOCKER_HOST` opens a new SSH connection per command, and the host's sshd (`MaxStartups 10:30:100`, `MaxSessions 10`) dropped 1 of 12 simultaneous connections in a test. Forwarded channels have no such limit: 40 parallel `docker version`, 12 parallel container runs and 12 parallel `buildx` calls all passed through the tunnel. The tunnel dies with the container, so restart it after a rebuild.
- Containers started there are not reachable on `localhost` of the devcontainer. The first container checks that `forgetool` works through the context. If it does not, only that step gets a local socket forward.
- The clean-up still only removes the run's own objects. The remote daemon has no devcontainer on it, but the baseline rule stays.
- **Capacity check of the remote host** (2026-12-01): 32 CPUs, 123 GB of memory with about 113 GB shown as used and about 7 GB available, no swap, and a ZFS-like 8.4 TB `/var/lib/docker`. The used memory is probably filesystem cache that gives way under pressure, but this is unconfirmed. Watch for out-of-memory kills with 12 parallel builds. If builds die unexpectedly, lower `args.window`. The host's sshd allows `MaxSessions 10` and `MaxStartups 10:30:100`, which is why the tunnel is used.
- **Parallel limit in practice:** the Docker side accepts 12 parallel builds. The real limit is the engine's agent cap, `min(16, CPUs - 2)`: 4 with 6 CPUs, 10 with 12. A window of 12 with fewer agent slots means containers wait for a slot.

#### Restart checklist after a container rebuild

1. `sh /config/.claude/ssh/restore.sh`: restores the SSH config, key link and `known_hosts`, and restarts the tunnel (a read-only `known_hosts` error is harmless).
2. Check `DOCKER_HOST=unix:///config/.claude/ssh/docker.sock docker info` shows `x86_64` and 32 CPUs.
3. `gh auth status`; log in again if needed.
4. Check the baseline in `/config/.claude/drafts-to-apps-state/` and that the Ubuntu base image is still on the remote.
5. Relaunch the rolling script with the same rows. Rows with `stage: "retest"` run the re-test; `stage: "ci"` rows wait for CI; the already-done check skips rows with an open or merged PR. A stopped run cannot be resumed from a new session.

### Stage zero and existing PRs

Every check counts except `GitGuardian Security Checks` and `license/cla`, which are ignored (GitGuardian is not required and can stay `in progress` for a long time, which made the first runs treat green PRs as pending). In particular `Build Success`, every Build and Test job and `Validate container-test.yaml` (the container-test lint) must be green. A failed lint is a real failure that goes to a fix round, even though `Build Success` does not depend on it.

CI is always read **first**, before any agent edits, builds or tests anything:

- **New PR (stage zero).** The `git mv` commit already carries the first-pass container files, so CI runs on them as soon as the draft PR exists. The script waits for that CI (the shared poller, not a sleeping agent), a Haiku agent reads the results and verifies them (see below). If the image built, the container ran and the tests passed on both architectures, the container goes straight to the [final step](#final-step-one-go). If CI failed, or is green but not verified, the Haiku summary is handed to the implement agent, and the normal flow starts.
- **Existing PR (takeover, retest, restart).** The first thing that happens to a row with a PR is the same Haiku read of its CI for the current head. A verified PR skips setup, implement, retest-prep and the whole local loop and goes to the final step.

### Final step: one go

Once CI for the current head is verified, a single Haiku agent does everything that is left, in one go, and afterwards the PR is **done** (no further CI wait, no follow-up round):

1. Remove the draft notes (`draft.md`, `plan.md`, `context/`, `urls.txt`) and push one `chore(<app>): remove draft notes` commit. They are not app files, so the verified result still holds.
2. Update the PR body (plan summary, and which boxes apply: when nothing ran locally, "Built container locally" and "Ran container tests" stay unchecked and the body says the tests were verified from the CI logs of both architectures).
3. Add the `automerge` label first, then `gh pr ready`, then enable squash auto-merge. A PR must never be ready without the label, and the agent re-checks both before it returns.

Then clean-up B runs and the slot is freed. Auto-merge waits for the checks of the notes commit, and the `Approve port PRs` workflow approves as before.

### CI shortcut: green CI replaces local testing

CI builds and tests both architectures, so a PR whose CI is green can skip the local loop, even when the local work is not finished (for example after a takeover of an existing PR). The check runs first of all for every container with an existing PR (a verified PR skips setup, implement, retest-prep and the local loop entirely), before every local round, and again before a PR is marked ready; a Haiku agent (`haiku-triage`) then checks the PR's CI for its **current head commit**:

1. **Pending** (no checks yet, or a required check still running): carry on with the local round as usual.
2. **Failed:** the first error lines and last 50 log lines become the summary for the next fix round.
3. **Green:** the agent does not trust the green mark alone. It fetches the `Build <app>` job logs and checks, for both `linux/amd64` and `linux/arm64`, that the image was built, the container started and the `container-test.yaml` tests really ran: the `container-test.yaml` checks (readiness waits, tcp/http/file checks, runner tests) executed and the Test step concluded success. `forgetool` prints no "N passed" count, so none is required; a skipped or missing Test step, `continue-on-error` or a Test job that did not run is not acceptable. It returns `verified` (with one line of evidence per architecture) or `unverified` (what is missing).
4. **Verified:** all further local testing is skipped and the script runs the [final step](#final-step-one-go) at once. The shared CI poller verifies the logs itself, so a green result it reports is already verified.
5. **Green but unverified:** treated as a real failure and sent to a fix round, so a test that never ran cannot be marked ready.
6. **Intermittent watch:** besides those checkpoints, a watcher agent (`haiku-triage`) runs every 5 minutes over all containers that are still in local work (implement, retest-prep, fix, build and test) and applies the same verification to their PRs. When one is verified, the shortcut is taken at the next step boundary, and a running local build and test round is cancelled. A new push (implement, retest-prep or fix) invalidates an earlier verification, so a verdict for an older head is ignored.

The PR body must say that the tests were verified from the CI logs and not run locally when the local loop was skipped, and the "Built container locally" and "Ran container tests" boxes stay unchecked in that case.

### The fix loop, run by the script

The script runs the loop itself, so it can count rounds and time without trusting an agent's count. Each round starts with the [CI shortcut](#ci-shortcut-green-ci-replaces-local-testing) check, and goes on with the steps below only when CI is not already green and verified:

1. **Haiku** (`haiku-triage`) runs the protocol steps in order and stops at the first one that fails:
   1. `docker buildx bake --print` in `apps/<app>/`, which must declare both `linux/amd64` and `linux/arm64`, with the Dockerfile mapping `TARGETARCH` to the right download and checksum for each
   2. `docker buildx bake --builder drafts-to-apps-<app> --set image-local.platform=<native> --set image-local.labels.org.trueforge.drafts-to-apps=<app> image-local`, where `<native>` is the host's own platform from `uname -m` (`linux/arm64` on this arm64 host). Never build a non-native platform locally (see [Local builds are native](#local-builds-are-native)). The builder and label are what the [clean-up](#clean-up) uses to find the run's objects)
   3. `docker run --read-only --tmpfs /tmp` with a new, empty `/config` volume, then a log check against the protocol's success criteria
   4. `forgetool containers test --image <image>:<version> --config ./apps/<app>/container-test.yaml`

   It always removes its scratch container and volume. It returns `{ green, failedStep, command, errorLines, logTail }`, with the first error lines and at most the last 50 log lines. The full log never leaves Haiku.
2. If it is green, the loop ends.
3. If not, a **new Sonnet agent** gets that summary plus `git log --oneline` of the branch. It finds the real cause, makes the smallest fix inside `apps/<app>/`, commits `fix(<app>): <root cause>` and pushes. Starting a new agent for each round keeps earlier rounds out of its context. The commits carry the history.

**Round limit:** at most 10 rounds per container, as the protocol requires. Rounds caused by a CI failure count too. After that, the status becomes `unfixable`:

1. Push any finished work to `port/<app>`, as a `fix(<app>): wip <reason>` commit if it is mid-fix.
2. Write `result.md` in the container's original draft folder on `main`, `drafts/<registry>/<difficulty>/<folder>/result.md`, with the same contents as for [timed-out](#time-limit) containers (the status is `unfixable`). The draft itself stays on `main`, because the move to `apps/` only ever existed on the branch, so it is restored by simply not merging. Commit `result.md` to `main` with the progress files, never on the `port/<app>` branch.
3. Close the PR with `gh pr close <pr> --comment "<summary and link to result.md>"`. The branch stays on the remote.
4. The container is then abandoned, so the [clean-up](#clean-up) runs.

### Time limit

The workflow may give up on a container that takes too long, even before the round limit is reached.

- **Budget:** active time per container depends on its difficulty: `easy` 1 hour, `medium` 2 hours, `hard` 3 hours and `very-hard` 4 hours. Active time is the sum of `endedAt - startedAt` of every agent that worked on that container: setup, implement, build and fix rounds, and CI fixes. Waiting in a queue or for CI does not count, so a container is not punished for the ones ahead of it or for a slow CI runner.
- **When it is checked:** by the script, before each round and before each CI fix. A step that is already running is not interrupted. The budget is checked when that step ends.
- **When the budget is used up:**
  1. Stop work on the container and set its status to `timed-out`.
  2. Commit and push any finished work on `port/<app>`, as a `fix(<app>): wip <reason>` commit if it is mid-fix. Never leave work only in the worktree.
  3. Write `result.md` in the container's original draft folder, `drafts/<registry>/<difficulty>/<folder>/result.md`, in the main checkout. Commit it to `main` together with `drafts/progress.md` (see [Progress and reporting](#7-progress-and-reporting)), never on the `port/<app>` branch.
  4. Add a timed-out note to the PR body with a link to that `result.md`. The PR stays a draft.
  5. The container is abandoned, so [clean-up](#clean-up) A runs.

`result.md` must let a person or a later run continue without reading the whole PR. It holds:

- the app, the target folder, the PR URL and the `port/<app>` branch,
- the status `timed-out`, the active time used, the number of rounds, and the stage it was in when it stopped,
- the last failing step, its command and the first error lines (the Haiku summary, not the full log),
- what was done (one line per commit on the branch) and what still looks wrong,
- the suspected cause and the next steps to try,
- any open or `UNVERIFIED` points from `plan.md`.

A draft folder with a `result.md` (from a `timed-out` or `unfixable` container) counts as [already done](#already-done), so a restarted run does not try it again. To retry it, delete `result.md`, and close or reuse its PR.

## 3. Git and PR flow per container

Each container works on its own branch, `port/<app>`, in its own worktree inside the repository, so containers in different stages never share a checkout and agents do not need access outside the working directory:

```sh
git fetch origin main
git worktree add ".worktrees/<app>" -b "port/<app>" origin/main
```

`.worktrees/` is listed in `.git/info/exclude` (see [Before you start](#8-before-you-start)), so it never shows up in a commit.

Steps, in order, each one in that worktree:

1. **Move the draft.** `git mv "drafts/<registry>/<difficulty>/<folder>" "apps/<app>"` (or copy the needed files for a non-primary row), then commit `feat(<app>): move draft to apps` and push with `git push -u origin port/<app>`.
2. **Open the draft PR** before any further work:

   ```sh
   gh pr create --draft --base main --head "port/<app>" \
     --title "feat(<app>): add <app> image" --body-file <body.md>
   ```

   Fill the body from [`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) and keep all its sections. Check "🧰 New container/image", leave the test boxes empty, and put `🤖 This PR is AI generated.` in Notes, with the source draft path and difficulty. Return the PR number to the script.
3. **Implement.** Sonnet updates the files. Commit `feat(<app>): add container files` and push.
4. **Fix loop.** As described in [the fix loop](#the-fix-loop-run-by-the-script). When handing off in the middle of the loop is safer than holding changes, commit `fix(<app>): wip <reason>`.
5. **Clean up the folder.** `draft.md`, `plan.md`, `context/` and `urls.txt` are not app files. They are removed in the [final step](#final-step-one-go), together with marking the PR ready, once CI is verified, and not earlier. The plan summary goes in the PR body. They stay in the git history.
6. **Update the PR body** (part of the [final step](#final-step-one-go)). Check only the boxes that really apply ("Built container locally", "Ran container tests", "Checked container logs for errors"). Say that local tests ran only on the host's native platform (or not at all, when the [CI shortcut](#ci-shortcut-green-ci-replaces-local-testing) was taken), and that CI builds and tests both architectures. Name anything else that was not tested, such as a database-dependent narrowed test.
7. **Hand over to CI.** Skipped when CI was already verified. Otherwise set the row's status to `ci-pending` and move on to the next container. The worktree and the local image stay until the clean-up.
8. **CI check** (see [CI checks](#ci-checks)). The `Pull Request` workflow runs `Build <app>` and `Build Success`. Classify each failure as the protocol says:
   - **Real failure:** fetch `gh run view <run-id> --log-failed --job <job-id>` and have Haiku shorten it to the same summary format as a local round. The container goes to the front of the queue for fix rounds. These rounds count towards the 10-round limit and the time budget.
   - **Infra noise** (registry rate limit, runner lost, cache, attestation): run `gh run rerun <run-id> --failed` once, then treat a second failure as real.
9. **Mark ready (final step, one go).** When all required checks are green and Haiku has verified from the logs that the tests ran and passed (see [CI shortcut](#ci-shortcut-green-ci-replaces-local-testing)), one agent removes the draft notes, pushes, updates the PR body and runs `gh pr ready <pr>`, then the [clean-up](#clean-up) runs. This moves the PR from draft to "Ready for review" and the PR is done. In the same agent, add the existing `automerge` label with `gh pr edit <pr> --add-label automerge` (never create labels), and enable squash auto-merge with `gh pr merge <pr> --auto --squash` where the repo allows it. Never merge directly and never use `--admin`. No "ready for review" label is used. Approval is not done by the pipeline: the `Approve port PRs` workflow ([`.github/workflows/approve-port-prs.yaml`](../.github/workflows/approve-port-prs.yaml)) approves `port/*` PRs with the bot once the `Pull Request` checks pass, but only when the PR is not a draft, its head is the tested commit and it touches a single `apps/<app>/` folder.
10. **Finish.** Nothing is waited for after the final step. Check that the clean-up left only Ubuntu layers and that the devcontainer is untouched, set the row's status to `ready`, and move on.

One PR changes exactly one `apps/<app>/` folder and the matching removal under `drafts/`. Never bundle apps.

### Clean-up

Every container cleans up after itself. The only Docker data the run leaves behind are the layers of the shared Ubuntu base image, `ghcr.io/trueforge-org/ubuntu`. Everything else that the run created is removed: the app's images, probe containers and volumes, and the run's own build cache.

**The clean-up never touches the devcontainer.** The devcontainer mounts the host's `/var/run/docker.sock`, so the run shares one Docker daemon with the devcontainer itself and with everything else on the host. The clean-up removes only objects the run can prove it created. It never removes:

- anything that existed before the run started (see the baseline in [Before you start](#8-before-you-start)),
- `oci.trueforge.org/containerforge/devcontainer` images, `vsc-*` images, `vscode*` volumes, or any container that runs one of them,
- `ghcr.io/trueforge-org/ubuntu` images (any tag or digest) and their layers,
- the `default` buildx builder or its build cache,
- any running container that is not `<app>-probe`.

"Never touches" is absolute. The run must not remove, re-pull, rebuild, retag, stop, restart or update any of these objects, not even to put them back afterwards. "Delete it and fetch it again" is not allowed. If a step would change one of them, skip that step and report it.

Never use broad commands such as `docker system prune`, `docker image prune`, `docker container prune`, `docker volume prune`, `docker builder prune`, `docker buildx prune` without `--builder drafts-to-apps`, or `docker rmi -f`. Every removal names exactly what it removes.

To make this possible, the run identifies its own objects in two ways:

- **Its own builder.** All builds use a separate builder, `drafts-to-apps` (created once at the start, see [Before you start](#8-before-you-start)), so the run's build cache never mixes with the devcontainer's build cache in the `default` builder.
- **A label on every image.** Haiku adds `--set image-local.labels.org.trueforge.drafts-to-apps=<app>` to the build command. The label is only on the local image. CI builds its own images without it.

The clean-up runs at exactly two moments:

- **A. When the workflow abandons a container.** This covers a container that becomes `unfixable` (10 rounds used up, locally or in CI), one that is `timed-out` (see [Time limit](#time-limit)), one that is `skipped` after its worktree was made, and one whose agent stops with an error. Clean up before the next container starts building.
- **B. When the PR is marked ready for review.** Right after `gh pr ready <pr>` succeeds.

Steps, run from the main checkout and not from the worktree:

```sh
# Images this run built for <app>, found by label (all rebuilds, tagged or not)
imgs=$(docker images -a -q --filter "label=org.trueforge.drafts-to-apps=<app>" | sort -u)

# Stopped containers made from those images, plus the probe container and volume
for i in $imgs; do docker ps -aq --filter "ancestor=$i" --filter status=exited; done \
  | sort -u | xargs -r docker rm
docker rm -f "<app>-probe" 2>/dev/null || true
docker volume rm "<app>-probe-config" 2>/dev/null || true

# The images themselves. No -f: if one is still in use, it fails and is reported.
# Their Ubuntu layers stay, because the Ubuntu base image is kept in the daemon.
echo "$imgs" | xargs -r docker rmi

# The run's own build cache only, never the default builder
docker buildx prune --builder drafts-to-apps -af

# The worktree (the branch is already pushed)
git worktree remove --force ".worktrees/<app>"
```

Before each `rm` or `rmi`, check the ID against the baseline file and skip it if it is there.

Then check the result:

- `docker images -a --filter "label=org.trueforge.drafts-to-apps=<app>"` is empty, and `docker ps -a` has no `<app>-probe` container.
- `ghcr.io/trueforge-org/ubuntu` is still in `docker images`.
- Every image, container and volume in the baseline still exists, and the devcontainer is still running.

If anything is left, record it in the work-list notes and in the report, but do not stop the run for it. If a baseline object or a devcontainer object is missing, stop the run and tell the operator.

The clean-up prunes the build cache that every build uses, so it only runs in the serial build loop (see [Concurrency](#4-concurrency)), never while another container builds. The PR stays open in both cases, and the branch stays on the remote.

## 4. Concurrency

The Workflow engine runs at most `min(16, CPUs - 2)` agents at the same time. With 6 CPUs that is **4**; with the 12 CPUs the operator sets in Docker Desktop it is **10**. The CPU count is the VM's allocation, not a devcontainer setting, and cannot be raised from inside the container. With a window of 12 and fewer agent slots, some containers wait for a slot. It also has no lock primitive, so the script builds its own scheduling.

### Rolling window

**At most 12 containers are open at the same time.** A container is open from the moment its setup starts until it has a final status: `ready`, `unfixable`, `timed-out` or `skipped`. A `ci-pending` container is still open and keeps its slot.

- **Refill:** as soon as a container gets a final status, its slot is free, and the next row of `worklist.tsv` enters the window right away. Its setup (worktree, `git mv`, draft PR) starts at once, next to whatever is building.
- **Order is kept:** new rows always come from the top of the work list. If a row is skipped by the [already done](#already-done) checks, the next one takes the slot.
- **Why 12:** the remote daemon (32 CPUs) removed the Docker limit, so the window is set by the operator at 12. It bounds the open draft PRs, worktrees and images to 12. A prompt mistake can affect up to 12 PRs before someone notices, so check the first PRs by hand. The script takes `args.window` (default 12, at most 16).

### The serial build loop is the build lock

One loop in the script works on one open container at a time: implement, fix rounds, CI fix rounds and clean-ups. Because only this loop builds or cleans up, no two builds ever share the Docker daemon, as the protocol requires. Setup agents run next to it, because they do not use Docker.

The loop picks its next container in this order:

1. a container sent back by a CI failure,
2. the earliest open container that has not been built yet.

### CI checks

No agent sits and waits for CI while other work is possible. Waiting would hold one of the 4 agent slots for 20 minutes or more per PR. Instead:

- **Between two containers**, the loop starts one Haiku agent that checks every `ci-pending` PR once, with `gh pr checks <pr>` (no `--watch`), and returns one line per PR: `green`, `pending`, `real failure` or `infra noise`. The loop then handles each one: mark ready and clean-up B (which frees the slot), re-run once, or queue fix rounds at the front.
- **When there is nothing to build**, because every open container is `ci-pending`, one Haiku agent polls them quietly: a shell loop that runs `gh pr checks` every 60 seconds and prints only the final state. It returns as soon as any PR is green or has failed, or after at most 30 minutes, with the same one-line results. A freed slot is then refilled at once.

### Length of a run

A single Workflow run may start at most 1000 agents. A container takes about 4 agents (setup, implement, finish, clean-up) plus 2 per round (Haiku and Sonnet fix) plus its share of CI checks, so at most about 30 with all 10 rounds used.

- The script counts the agents it has started. When fewer than `30 × window` remain (360 with 12 open containers), it stops refilling the window. It finishes the open containers, commits progress and returns, logging how far it got.
- The next run continues from the work list. Open `ci-pending` containers of the previous run enter its window first.
- Builds run one at a time at about 15 to 30 minutes each, so all 678 take roughly 7 to 14 days of running time, spread over several runs. Start each new run by hand or with `/loop`.
- **Pilot:** the first run uses `args: { maxContainers: 5 }`, so it stops refilling after 5 containers. Check those PRs by hand before starting the full run.

## 5. Base images and downstream impact

No draft is used as a `FROM` base by another draft (see [Prepare](#1-prepare-work-list-and-order)). If the implement agent finds one, it marks the row and the operator moves it ahead of its consumers. Write `apps/<app>/DOWNSTREAM_CHANGES.md` only when an existing app under `apps/` is affected, as `copilot-instructions.md` describes.

## 6. Workflow script outline

Load the `workflow-authoring` skill before writing the real script. This is only the outline:

```js
export const meta = {
  name: 'drafts-to-apps',
  description: 'Port drafts to apps/<app> in a rolling window of 12: implement, test, open PRs, check CI',
  phases: [
    { title: 'Prepare' }, { title: 'Setup' }, { title: 'Build' }, { title: 'CI' }, { title: 'Report' },
  ],
}

// args: { window = 12 (max 16), maxContainers = Infinity, maxRounds = 10, budgetSeconds = by difficulty: easy 3600, medium 7200, hard 10800, very-hard 14400 }
// No Date.now(): every container agent returns { startedAt, endedAt } from `date +%s`,
// and the script adds them up per container for the time budget.
// The script counts agent() calls and stops refilling the window below `30 × window` agents left.
// No plan-check stage: plan.md is used as it is.
//
// Prepare (haiku): read drafts/worklist.tsv, apply the "already done" checks, return the
//   open rows in order, with ci-pending rows from earlier runs first.
//
// open = []                                   // at most `window` containers
// refill(): while open.length < window and rows are left:
//   take the next row; start setup right away (haiku, not awaited by the loop):
//     worktree, git mv, commit, push, gh pr create --draft → { pr }
//
// Build loop (this loop is the build lock):
//   refill()
//   pick: a container sent back by CI first, else the earliest open one not built yet
//   if one was picked:
//     await its setup
//     implement – sonnet: update files, commit, push
//     rounds    – up to maxRounds and budgetSeconds:
//                   agent(..., { agentType: 'haiku-triage', schema: ROUND }) → summary
//                   if green: break
//                   agent(fix prompt with summary + git log, { model: 'sonnet' })
//     finish    – sonnet: remove draft notes, update PR body; status ci-pending
//     on unfixable / timed-out / error:
//                   push wip; for timed-out and unfixable write drafts/.../<folder>/result.md on main;
//                   clean-up (A); final status → slot is free
//     CI check  – haiku: one gh pr checks pass over every ci-pending PR
//   else (every open container is ci-pending):
//     CI poll   – haiku: quiet poll, returns on the first change or after ≤30 min
//   handle CI results:
//     green       → gh pr ready, clean-up (B), status ready → slot is free
//     real fail   → shorten log, send the container back for fix rounds
//     infra noise → gh run rerun --failed once
//   every 5 final statuses: haiku commits drafts/progress.md, worklist.tsv and any
//     result.md to main
//   stop when the work list is empty and no container is open
//
// Clean-up only ever removes the run's own objects (see the Clean-up section).
// After the last run: docker buildx rm drafts-to-apps.
//
// Each row returns { app, difficulty, pr, status, rounds, activeSeconds, notes }, where
// status is 'ready' | 'ci-pending' | 'unfixable' | 'timed-out' | 'skipped'.
// Report: write drafts/progress.md and return the summary table.
```

Restart a stopped run with `resumeFromRunId`. The [already done](#already-done) checks also make a new run safe.

## 7. Progress and reporting

- Keep `drafts/progress.md` and the status columns of `drafts/worklist.tsv` up to date on `main` (one line per container: app, difficulty, PR URL, status, rounds, active time, last error). Commit them to `main` after every 5 containers that reach a final status, and at the end of a run, so they never make a container PR touch two folders. Commit any new `result.md` files in the same commit. Only the build loop writes to the main checkout, so these commits never race.
- At the end of each run, report the totals per status and per difficulty, and list every `unfixable`, `timed-out`, `skipped` and still `ci-pending` container with its reason. For `timed-out` containers, link their `result.md`.

## 8. Before you start

- Docker with buildx, `forgetool`, and `gh` logged in with push rights to the repository.
- Run [Prepare](#1-prepare-work-list-and-order) and have the operator review `drafts/worklist.tsv`, in particular the clash and multi-target decisions.
- Add `.worktrees/` to `.git/info/exclude` (local only, nothing to commit).
- The run uses the remote Docker daemon through the `remote` context (see [Remote Docker daemon](#remote-docker-daemon)); the old plan of sharing the devcontainer's daemon through the mounted socket no longer applies. Before the first container:
  - Save a baseline of what already exists, so the [clean-up](#clean-up) never removes it: `docker images -aq`, `docker ps -aq` and `docker volume ls -q`, each to a file in the run's state folder (not under `apps/` or `drafts/`).
  - Make sure the Ubuntu base image is in the daemon, at the digest the apps use. If `ghcr.io/trueforge-org/ubuntu` is already there, leave it exactly as it is: it is a protected object, so do not re-pull, retag or update it. Only if it is missing, pull it once, for example `docker pull ghcr.io/trueforge-org/ubuntu:26.04@sha256:…`. From then on it is protected like the rest. App images share its layers, so those layers stay when an app image is removed.
  - Create the run's own builder: `docker buildx create --name drafts-to-apps --driver docker-container`. Do not make it the default builder, so the devcontainer keeps using `default`. After the last run, remove it with `docker buildx rm drafts-to-apps`.
- Check the number of CPUs (`nproc`). The engine runs at most `min(16, CPUs - 2)` agents at once (set the VM to 12 CPUs for 10), and the run needs at least 2 (one build agent and one setup or CI agent).
- Tell the user about the Contributor License Agreement. They must sign it themselves at <https://cla-assistant.io/trueforge-org/containerforge>, and the `license/cla` check on each PR shows its status.
- Cost: 678 drafts means about 678 PRs and CI runs, and roughly 7 to 12 agents per container: Haiku for setup, tests, CI checks and bookkeeping, Sonnet for implementing and fixing. The first run is a pilot of 5 `easy` drafts (see [Length of a run](#length-of-a-run)). Check its PRs by hand before starting the full run.
- Starting the run is the user's approval to push branches and open PRs. Get that approval explicitly at the start.

## 9. Decisions and open questions

Decided by the operator:

1. `plan.md`, `draft.md`, `context/` and `urls.txt` are removed from `apps/<app>/` before review.
2. `unfixable` containers: the PR is closed, the draft stays on `main`, and a `result.md` with a summary is written in the draft folder.
3. The time budget depends on difficulty (see [Time limit](#time-limit)).
4. After the 5-container pilot, the run continues until the work list is empty, with no scheduled pauses.

5. Target names follow the plan. Every row with a name conflict is excluded from the work list (36 rows, listed below). No `skipped` rows are written for them.
6. `gh pr ready` marks the PR ready for review, and the `automerge` label and squash auto-merge are added to it at the same time. No "ready for review" label is used.
7. The CLA is signed, and pushing branches and opening the 5 pilot PRs is approved.

Excluded because of name conflicts: `authentik-ldap`, `authentik-proxy`, `authentik-radius`, `geoipupdate` (authentik in two difficulty folders), `jupyter-all-spark`, `jupyter-datascience`, `jupyter-minimal`, `jupyter-pyspark`, `jupyter-r`, `jupyter-scipy`, `jupyter-tensorflow` (jupyter in two difficulty folders), `dispatcharr`, `gatus`, `humhub`, `lancache-monolithic`, `ollama`, `portainer`, `rsshub` (each in two drafts). Their draft folders stay in `drafts/` untouched.

8. Approval is done by the repo's own `Approve port PRs` workflow with the existing bot secret (`OR_PAT`), through the `hmarr/auto-approve-action` that `automerge.yaml` already uses. Agents never use a pasted token or approve PRs themselves. The workflow is on `main`.
9. Easy drafts are implemented by Haiku, and the first fix round is Haiku (see section 2). If more than about 30% of easy containers need a Sonnet fallback, switch easy implement back to Sonnet.
10. No `LICENSE`, `NOTICE` or other legal files are copied into images, and `dockerfile.instructions.md` no longer requires it.

Still open:

1. Should the number of open draft PRs be capped? Each `ci-pending` PR keeps its worktree and local image until CI is green.
