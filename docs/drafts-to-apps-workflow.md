# Drafts to apps: conversion workflow

A plan for a future Workflow run that turns every draft under `drafts/` into a built, running and tested image under `apps/<app>/`, with one pull request per container. Nothing in this document has been run yet.

## Goal

`drafts/<registry>/<difficulty>/<folder>/` holds 678 draft folders. Each has `draft.md`, `plan.md`, `context/`, usually `urls.txt`, and (for 673 of them) first, untested container files written in an earlier pass. The workflow takes each draft through these steps:

1. Open a draft PR and move the folder to `apps/<app>/`.
2. Rewrite `plan.md` from the `context/` folder (Opus).
3. Update the container files to match the plan (Sonnet).
4. Build, run and test the image, with a fix loop (Haiku reports, Sonnet fixes).
5. Push as it goes, wait for CI, and mark the PR ready for review when CI is green.
6. Clean up after itself, so that only the Ubuntu base image layers are left in Docker, without touching anything the devcontainer uses (see [Clean-up](#clean-up)).

## Rules that apply to every step

Every agent follows these files and reads them itself, not from a summary:

- [`AGENTS.md`](../AGENTS.md) and [`.github/copilot-instructions.md`](../.github/copilot-instructions.md)
- The matching files in [`.github/instructions/`](../.github/instructions/), for each file type touched
- [`build-test-protocol.instructions.md`](../.github/instructions/build-test-protocol.instructions.md), the source of truth for the build, run and test loop, the 10-round limit, log success criteria and the database exception

Ignore `porting/`. Never weaken a test assertion to make it pass. Never force-push and never amend a pushed commit.

## 1. Work list and order

Build the list from every folder that has a `plan.md`:

```sh
find drafts -name plan.md -printf '%h\n'
```

Sort it in this order:

1. **Difficulty**, taken from the folder path: `easy`, then `medium`, then `hard`, then `very-hard`. All easy drafts across all registries come before the first medium one.
2. **Role**, from the `Role:` field in the `plan.md` header: `main` before `sidecar` and `draft`. Main apps and possible base images then land before the sidecars that need them.
3. **Registry** folder name, then **folder** name, alphabetically.

Get the target name from the `Target: apps/<app>/` field in the `plan.md` header. Save the sorted list with columns `folder`, `difficulty`, `role`, `target` to `drafts/worklist.tsv` before the run starts, so the order is fixed and can be reviewed.

### Edge cases to settle before starting a container

- **Several targets in one folder.** For example `jupyter` (7 images), the authentik outposts, and `kitchenowl` with `kitchenowl-web`. Use one PR per target app: the first target gets the `git mv`, and the others copy only the files they need from the draft folder.
- **Target clashes.** Two drafts can name the same target (for example the gatus sidecar draft also targets `apps/gatus/`), or the target already exists in `apps/`. Opus picks a unique name (for example `<app>-<role>`) or marks the draft `skipped`, and writes down the choice in `plan.md`. Never overwrite an existing `apps/<app>/`.
- **Already done.** Skip a draft when an open or merged PR already exists for its branch, or when `apps/<target>/` exists and the folder is gone from `drafts/`. Also skip it when its draft folder has a `result.md` (see [Time limit](#time-limit)). With this check, a run that stopped part-way can be restarted safely.

## 2. Models and their jobs

| Stage | Model | Reads | Writes | Must not |
| --- | --- | --- | --- | --- |
| Plan | Opus | `context/*`, [`docs/context/INDEX.md`](context/INDEX.md) for shared sources, the current `plan.md` and draft files, `draft.md` only if something is unclear | `plan.md` only (full rewrite) | Edit any other file |
| Implement and fix | Sonnet | `plan.md`, the instruction files for each file type, a close sibling under `apps/` | `Dockerfile`, `docker-bake.hcl`, `settings.yaml`, `container-test.yaml`, `start.sh`, `defaults/`, `root/`, `etc/` and so on | Edit `draft.md` |
| Build and test | Haiku (`haiku-triage`), started by Sonnet as its own sub-agent | The app folder | Nothing | Fix anything |

### Opus: rewrite `plan.md`

Opus rewrites `plan.md` in full, keeping the existing section layout. It checks every fact against the sources in `context/`: version and renovate annotation, license, download and checksum source, base image (the current `ghcr.io/trueforge-org/...` digest), ports, environment variables, `/config` layout, dependencies, architectures, target file list, test assertions and readiness log line. Anything it cannot verify is marked `UNVERIFIED`, and open questions are listed at the end. It also settles the target name (see the edge cases above).

### Sonnet: update the files, then own the fix loop

Sonnet reads the instruction files for each file type it touches, then brings every file except `draft.md` in line with `plan.md`. Next it starts Haiku for the build and test steps. When Haiku reports a failure, Sonnet finds the real cause, makes the smallest fix inside `apps/<app>/`, commits and pushes, and starts Haiku again.

### Haiku: build and test

Haiku runs the protocol steps in order and stops at the first one that fails:

1. `docker buildx bake --print` in `apps/<app>/`
2. `docker buildx bake --builder drafts-to-apps --set image-local.platform=linux/amd64 --set image-local.labels.org.trueforge.drafts-to-apps=<app> image-local` (the builder and label are what the [clean-up](#clean-up) uses to find the run's objects)
3. `docker run --read-only --tmpfs /tmp` with a new, empty `/config` volume, then a log check against the protocol's success criteria
4. `forgetool containers test --image <image>:<version> --config ./apps/<app>/container-test.yaml`

It always removes its scratch container and volume. It returns a short summary: which step failed, the command, the first error lines, and the last ~50 log lines (or `all green`). The full log never goes back to Sonnet.

**Round limit:** at most 10 Haiku rounds per container, as the protocol requires. After that, Sonnet stops, sets the status to `unfixable` with the last error, writes that in the PR body, and the PR stays a draft. The container is then abandoned, so the [clean-up](#clean-up) runs.

### Time limit

The workflow may give up on a container that takes too long, even before the round limit is reached.

- **Budget:** 2 hours of active time per container by default (see the open questions). Active time is time spent in Plan, in the build stage while holding the build lock, and waiting for CI. Waiting in the queue for a Plan slot or for the build lock does not count, so a container is not punished for the ones ahead of it.
- **When it is checked:** before each Haiku round, before each CI wait, and after each CI wait. A step that is already running is not interrupted. The budget is checked when that step ends.
- **When the budget is used up:**
  1. Stop work on the container and set its status to `timed-out`.
  2. Commit and push any finished work on `port/<app>`, as a `fix(<app>): wip <reason>` commit if it is mid-fix. Never leave work only in the worktree.
  3. Write `result.md` in the container's original draft folder, `drafts/<registry>/<difficulty>/<folder>/result.md`, in the main checkout. Commit it to `main` in the same small batches as `drafts/progress.md` (see [Progress and reporting](#7-progress-and-reporting)), never on the `port/<app>` branch.
  4. Add a timed-out note to the PR body with a link to that `result.md`. The PR stays a draft.
  5. The container is abandoned, so [clean-up](#clean-up) A runs.

`result.md` must let a person or a later run continue without reading the whole PR. It holds:

- the app, the target folder, the PR URL and the `port/<app>` branch,
- the status `timed-out`, the active time used, the number of rounds, and the stage it was in when it stopped,
- the last failing step, its command and the first error lines (the Haiku summary, not the full log),
- what was done (one line per commit on the branch) and what still looks wrong,
- the suspected cause and the next steps to try,
- any open or `UNVERIFIED` points from `plan.md`.

A draft folder with a `result.md` counts as done for the [already done](#edge-cases-to-settle-before-starting-a-container) check, so a restarted run does not try it again. To retry it, delete `result.md`, and close or reuse its PR.

## 3. Git and PR flow per container

Each container works on its own branch, `port/<app>`, in its own worktree, so containers in different stages never share a checkout:

```sh
git fetch origin main
git worktree add "../wt/<app>" -b "port/<app>" origin/main
```

Steps, in order, each one in that worktree:

1. **Move the draft.** `git mv "drafts/<registry>/<difficulty>/<folder>" "apps/<app>"`, then commit `feat(<app>): move draft to apps` and push with `git push -u origin port/<app>`.
2. **Open the draft PR** before any further work:

   ```sh
   gh pr create --draft --base main --head "port/<app>" \
     --title "feat(<app>): add <app> image" --body-file <body.md>
   ```

   Fill the body from [`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) and keep all its sections. Check "🧰 New container/image", leave the test boxes empty, and put `🤖 This PR is AI generated.` in Notes, with the source draft path and difficulty. Save the PR number in the work list.
3. **Plan.** Opus rewrites `plan.md`. Commit `docs(<app>): update plan` and push.
4. **Implement.** Sonnet updates the files. Commit `feat(<app>): add container files` and push.
5. **Fix loop.** After each fix that turns a step green, commit `fix(<app>): <root cause>` and push. When handing off in the middle of the loop is safer than holding changes, commit `fix(<app>): wip <reason>`.
6. **Clean up the folder.** `draft.md`, `plan.md`, `context/` and `urls.txt` are not app files. By default, remove them in a commit `chore(<app>): remove draft notes` once the local loop is green. Put a short summary of the plan (version, sources, open questions) in the PR body. They stay in the git history. See the open questions below.
7. **Update the PR body.** Check only the boxes that really apply ("Built container locally", "Ran container tests", "Checked container logs for errors"). Name anything that was not tested, such as arm64 or a database-dependent narrowed test.
8. **Wait for CI.** Use `gh pr checks <pr> --watch --fail-fast`. The `Pull Request` workflow runs `Build <app>` and `Build Success`. Classify each failure as the protocol says:
   - **Real failure:** fetch `gh run view <run-id> --log-failed --job <job-id>`, have Haiku shorten it, give the summary to Sonnet, fix, push, and wait again. These rounds count towards the 10-round limit.
   - **Infra noise** (registry rate limit, runner lost, cache, attestation): run `gh run rerun <run-id> --failed` once, then treat a second failure as real.
9. **Mark ready.** When all required checks are green, run `gh pr ready <pr>`, then run the [clean-up](#clean-up). This moves the PR from draft to "Ready for review". [`.github/labels.yaml`](../.github/labels.yaml) has no "ready for review" label. If you also want a label, add it there first, then run `gh pr edit <pr> --add-label <label>`.
10. **Finish.** Check that the clean-up left only Ubuntu layers and that the devcontainer is untouched, mark the work-list row `ready`, and move on.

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

- **A. When the workflow abandons a container.** This covers a container that becomes `unfixable` (10 rounds used up, locally or in CI), one that is `timed-out` (see [Time limit](#time-limit)), one that is `skipped` after its worktree was made, and one whose agent stops with an error. Clean up before the next container starts its build stage.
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
git worktree remove --force "../wt/<app>"
```

Before each `rm` or `rmi`, check the ID against the baseline file and skip it if it is there.

Then check the result:

- `docker images -a --filter "label=org.trueforge.drafts-to-apps=<app>"` is empty, and `docker ps -a` has no `<app>-probe` container.
- `ghcr.io/trueforge-org/ubuntu` is still in `docker images`.
- Every image, container and volume in the baseline still exists, and the devcontainer is still running.

If anything is left, record it in the work-list notes and in the report, but do not stop the run for it. If a baseline object or a devcontainer object is missing, stop the run and tell the operator.

The run's build cache is shared by all builds, so the clean-up runs under the build lock (see [Concurrency](#4-concurrency)). The PR stays open in both cases, and the branch stays on the remote.

One PR changes exactly one `apps/<app>/` folder and the matching removal under `drafts/`. Never bundle apps.

## 4. Concurrency

The build protocol does not allow parallel builds across apps, and every build uses the same local Docker daemon. So:

- **Plan** (Opus) may run up to 3 containers ahead of the build stage, each in its own worktree.
- **Implement, build and test** (Sonnet with Haiku) runs for **one container at a time**, behind a single lock.
- **CI wait** does not hold the lock. While a container waits for CI, the next one starts building. A CI failure puts the container back in the queue for the build lock.
- **Clean-up** takes the build lock, because it prunes the `drafts-to-apps` build cache that every build uses. A clean-up for a container that went green in CI waits until the container currently building has finished its build stage, then runs before the next one starts.

Order is kept: a container cannot enter the build stage before every container listed earlier in `worklist.tsv` has entered it.

## 5. Base images and downstream impact

If a draft's image is used as a `FROM` base by another draft, it should already come earlier because of the role sort. If not, move it ahead of its consumers in the work list. Write `apps/<app>/DOWNSTREAM_CHANGES.md` only when an existing app under `apps/` is affected, as `copilot-instructions.md` describes.

## 6. Workflow script outline

Load the `workflow-authoring` skill before writing the real script. This is only the outline:

```js
export const meta = {
  name: 'drafts-to-apps',
  description: 'Move each draft to apps/<app>, plan, implement, test, open a PR and wait for CI',
  phases: [
    { title: 'Prepare' }, { title: 'Plan' }, { title: 'Build' }, { title: 'CI' }, { title: 'Report' },
  ],
}

// Prepare: read drafts/worklist.tsv (sorted easy → medium → hard → very-hard, main first),
// drop rows that are already done (PR exists or the target is already in apps/).
//
// For each row, in order:
//   setup   – worktree, git mv, commit, push, gh pr create --draft      (plain agent, sonnet)
//   plan    – opus agent rewrites apps/<app>/plan.md, commit, push        (≤3 ahead)
//   build   – sonnet agent under a single build lock:
//               update files → commit/push
//               loop ≤10: Agent(haiku-triage) runs steps 1–4 → summary
//                         if failed: fix → commit/push
//               clean up draft notes, update PR body
//               if unfixable: clean-up (A), under the build lock
//               time budget checked before each round and CI wait; if over:
//                 push wip, write drafts/.../<folder>/result.md on main,
//                 status timed-out, clean-up (A)
//   ci      – sonnet agent: gh pr checks --watch; on real failure re-queue for build
//   ready   – gh pr ready, then clean-up (B) under the build lock:
//               remove only the run's own objects: images labelled
//               org.trueforge.drafts-to-apps=<app>, their stopped containers, the probe
//               container and volume, the drafts-to-apps build cache, the worktree.
//               Never touch the devcontainer or anything in the baseline.
// End of run: docker buildx rm drafts-to-apps (the builder and its cache).
//
// Each row returns { app, difficulty, pr, status: 'ready'|'unfixable'|'timed-out'|'skipped', rounds, notes }.
// Report: write drafts/progress.md and return the summary table.
```

Restart a stopped run with `resumeFromRunId`. The "already done" check also makes a new run safe.

## 7. Progress and reporting

- Keep `drafts/progress.md` up to date on `main` (one line per container: app, difficulty, PR URL, status, rounds, last error). Commit it in small batches, for example after every 10 containers, so it never makes a container PR touch two folders. Commit any new `result.md` files in the same batches.
- At the end, report the totals per status and per difficulty, and list every `unfixable`, `timed-out` and `skipped` container with its reason. For `timed-out` containers, link their `result.md`.

## 8. Before you start

- Docker with buildx, `forgetool`, and `gh` logged in with push rights to the repository.
- The run shares the host's Docker daemon with the devcontainer, through the mounted socket. Before the first container:
  - Save a baseline of what already exists, so the [clean-up](#clean-up) never removes it: `docker images -aq`, `docker ps -aq` and `docker volume ls -q`, each to a file in the run's state folder (not under `apps/` or `drafts/`).
  - Make sure the Ubuntu base image is in the daemon, at the digest the apps use. If `ghcr.io/trueforge-org/ubuntu` is already there, leave it exactly as it is: it is a protected object, so do not re-pull, retag or update it. Only if it is missing, pull it once, for example `docker pull ghcr.io/trueforge-org/ubuntu:26.04@sha256:…`. From then on it is protected like the rest. App images share its layers, so those layers stay when an app image is removed.
  - Create the run's own builder: `docker buildx create --name drafts-to-apps --driver docker-container`. Do not make it the default builder, so the devcontainer keeps using `default`. At the end of the run, remove it with `docker buildx rm drafts-to-apps`.
- Tell the user about the Contributor License Agreement. They must sign it themselves at <https://cla-assistant.io/trueforge-org/containerforge>, and the `license/cla` check on each PR shows its status.
- Cost: 678 drafts means about 678 PRs and CI runs, plus one Opus, one Sonnet and several Haiku agents per container. Run a pilot of about 5 `easy` drafts first and check the PRs by hand before the full run.
- Starting the run is the user's approval to push branches and open PRs. Get that approval explicitly at the start.

## 9. Open questions for the operator

1. Should `plan.md`, `draft.md`, `context/` and `urls.txt` be removed from `apps/<app>/` before review (the default above), kept, or moved somewhere else?
2. Is `gh pr ready` enough, or should a "ready for review" label also be added to `labels.yaml` and applied?
3. How far should Opus plan ahead (default 3)? Can CI waits overlap without limit, or should the number of open draft PRs be capped?
4. Should `unfixable` containers stay as draft PRs (default) or be closed, with the draft restored under `drafts/`?
5. Is 2 hours of active time per container the right budget? Should it depend on difficulty, for example more time for `hard` and `very-hard`?
