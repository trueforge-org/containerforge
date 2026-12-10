# Plan: move drafts to apps, open draft PRs, auto-merge the green ones

Status: proposed, not started. Nothing has been pushed or opened.

Written for: the operator (Kjeld) and the agents that will run it.

## Scope

- Source: the 663 draft folders under `drafts/<registry>/<difficulty>/<folder>/`. Each has a `plan.md` and `draft.md`.
- Target: `apps/<app>/` on a per-app branch `port/<app>`.
- Existing `apps/` already has 202 folders. Those names are not touched.
- This plan does not use `docs/drafts-to-apps-workflow.md` or its scripts.

## Phases

### 1. Inventory (read-only)

- List every draft folder with its registry, difficulty and target name. The target is the folder name, unless `plan.md` names a different app.
- Flag a target that already exists under `apps/` on `main`, or that is used by more than one draft. Flagged drafts are listed and skipped. They are not renamed or merged without the operator's decision.
- Flag a folder that holds more than one image (for example a `jupyter` set). The first image gets the move, and the others are reported and skipped.
- Check that `automerge` exists as a label. Labels are never created.
- Output: `docs/drafts-to-apps-inventory.tsv` for review.

### 2. Pilot (5 drafts, easy only)

- For each pilot draft, create `port/<app>` from `origin/main`, run `git mv` of the folder to `apps/<app>/`, and commit with `feat(<app>): move draft to apps`.
- In the same commit, remove `draft.md`, `plan.md`, `context/` and `urls.txt`. Those are notes, not app files. Removing them now means CI runs once on the final content.
- Push, then `gh pr create --draft` with the PR template. Keep every section. Put `🤖 This PR is AI generated.` in Notes. Leave the local test boxes unchecked, because the tests run in CI and not locally.
- Stop after the pilot and check the five PRs by hand before going on.

### 3. Full draft PRs

- Repeat phase 2 for every draft that passed the inventory. Run it sequentially in a script, one worktree per branch, so that a failure stops only its own row.
- Record each PR number and the result in `docs/drafts-to-apps-inventory.tsv`.
- Do not change container file contents. Failing CI is reported, not fixed, in this plan.

### 4. Wait for CI and analyse it

- Wait for the `Pull Request` checks on each PR. Ignore `GitGuardian Security Checks` and `license/cla`.
- A Haiku agent reads each PR's checks. It also reads the `Build <app>` job logs for `linux/amd64` and `linux/arm64`.
- A PR is **green and verified** only when all of these hold for the current head commit:
  - the image built on both architectures,
  - the container started,
  - the `container-test.yaml` checks ran and the Test step concluded success (not skipped, not `continue-on-error`).
- Anything else is **not green**. It stays a draft, and its failure line is recorded in the inventory.

### 5. Ready, label and auto-merge (only green and verified PRs)

For each green and verified PR, in this order:

1. `gh pr edit <pr> --add-label automerge`
2. `gh pr ready <pr>`
3. `gh pr merge <pr> --auto --squash`

Never merge directly. Never use `--admin`. Re-check the label and the ready state before returning. A PR must never be ready without the label.

## Rules for every step

- Use Haiku for the inventory, the CI reads, the log checks and the bookkeeping. Scripts handle the git and `gh` calls, because they are mechanical.
- Use the Conventional Commit style: `feat(<app>): ...` for the move, and the PR title `feat(<app>): add <app> image`.
- Target `main`.
- Do not force-push and do not amend pushed commits.
- Do not copy `LICENSE`, `NOTICE` or other legal files into images (operator decision).
- Do not weaken a test to get green.

## Things the operator must decide or do

1. **CLA.** Contributions need a signed Contributor License Agreement at <https://cla-assistant.io/trueforge-org/containerforge>. Only the operator can sign it. The `license/cla` check shows the status on each PR.
2. **Approval for phase 3.** Hundreds of draft PRs and CI runs are a large, visible change, so the full run needs an explicit go-ahead after the pilot.
3. **Auto-merge is final.** Once a PR is set to auto-merge and its checks pass, it merges to `main` without another review step. Confirm that this is intended for every green PR.
4. **Clashes and multi-image folders.** The inventory lists them. Each needs a decision before its draft is moved.

## Expected numbers

- At most 663 draft PRs, one per flagged-free draft. The exact count comes from phase 1.
- Each PR triggers CI on amd64 and arm64. Expect long queues on the runners.

## Not covered

- Fixing failing containers. A failing PR is reported as not green, and fixing it is a separate job.
- Removing the drafts from `main`. That happens only when the PR merges.
