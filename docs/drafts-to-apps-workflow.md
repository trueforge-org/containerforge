# Drafts to apps: conversion workflow

A plan for a future Workflow run that turns every draft under `drafts/` into a built, running and tested image under `apps/<app>/`, with one pull request per container. Nothing in this document has been run yet.

## Goal

`drafts/<registry>/<difficulty>/<folder>/` holds 678 draft folders. Each has `draft.md`, `plan.md`, `context/`, usually `urls.txt`, and (for 673 of them) first, untested container files written in an earlier pass. The workflow takes each draft through these steps:

1. Open a draft PR and move the folder to `apps/<app>/`.
2. Rewrite `plan.md` from the `context/` folder (Opus).
3. Update the container files to match the plan (Sonnet).
4. Build, run and test the image, with a fix loop (Haiku reports, Sonnet fixes).
5. Push as it goes, wait for CI, and mark the PR ready for review when CI is green.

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
- **Already done.** Skip a draft when an open or merged PR already exists for its branch, or when `apps/<target>/` exists and the folder is gone from `drafts/`. With this check, a run that stopped part-way can be restarted safely.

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
2. `docker buildx bake --set image-local.platform=linux/amd64 image-local`
3. `docker run --read-only --tmpfs /tmp` with a new, empty `/config` volume, then a log check against the protocol's success criteria
4. `forgetool containers test --image <image>:<version> --config ./apps/<app>/container-test.yaml`

It always removes its scratch container and volume. It returns a short summary: which step failed, the command, the first error lines, and the last ~50 log lines (or `all green`). The full log never goes back to Sonnet.

**Round limit:** at most 10 Haiku rounds per container, as the protocol requires. After that, Sonnet stops, sets the status to `unfixable` with the last error, writes that in the PR body, and the PR stays a draft.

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
9. **Mark ready.** When all required checks are green, run `gh pr ready <pr>`. This moves the PR from draft to "Ready for review". [`.github/labels.yaml`](../.github/labels.yaml) has no "ready for review" label. If you also want a label, add it there first, then run `gh pr edit <pr> --add-label <label>`.
10. **Finish.** Run `git worktree remove "../wt/<app>"`, mark the work-list row `ready`, and move on.

One PR changes exactly one `apps/<app>/` folder and the matching removal under `drafts/`. Never bundle apps.

## 4. Concurrency

The build protocol does not allow parallel builds across apps, and every build uses the same local Docker daemon. So:

- **Plan** (Opus) may run up to 3 containers ahead of the build stage, each in its own worktree.
- **Implement, build and test** (Sonnet with Haiku) runs for **one container at a time**, behind a single lock.
- **CI wait** does not hold the lock. While a container waits for CI, the next one starts building. A CI failure puts the container back in the queue for the build lock.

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
//   ci      – sonnet agent: gh pr checks --watch; on real failure re-queue for build
//   ready   – gh pr ready, remove worktree
//
// Each row returns { app, difficulty, pr, status: 'ready'|'unfixable'|'skipped', rounds, notes }.
// Report: write drafts/progress.md and return the summary table.
```

Restart a stopped run with `resumeFromRunId`. The "already done" check also makes a new run safe.

## 7. Progress and reporting

- Keep `drafts/progress.md` up to date on `main` (one line per container: app, difficulty, PR URL, status, rounds, last error). Commit it in small batches, for example after every 10 containers, so it never makes a container PR touch two folders.
- At the end, report the totals per status and per difficulty, and list every `unfixable` and `skipped` container with its reason.

## 8. Before you start

- Docker with buildx, `forgetool`, and `gh` logged in with push rights to the repository.
- Tell the user about the Contributor License Agreement. They must sign it themselves at <https://cla-assistant.io/trueforge-org/containerforge>, and the `license/cla` check on each PR shows its status.
- Cost: 678 drafts means about 678 PRs and CI runs, plus one Opus, one Sonnet and several Haiku agents per container. Run a pilot of about 5 `easy` drafts first and check the PRs by hand before the full run.
- Starting the run is the user's approval to push branches and open PRs. Get that approval explicitly at the start.

## 9. Open questions for the operator

1. Should `plan.md`, `draft.md`, `context/` and `urls.txt` be removed from `apps/<app>/` before review (the default above), kept, or moved somewhere else?
2. Is `gh pr ready` enough, or should a "ready for review" label also be added to `labels.yaml` and applied?
3. How far should Opus plan ahead (default 3)? Can CI waits overlap without limit, or should the number of open draft PRs be capped?
4. Should `unfixable` containers stay as draft PRs (default) or be closed, with the draft restored under `drafts/`?
