# Plan: move drafts to apps, open draft PRs, automerge what passes CI

Written for: the maintainer (Kjeld Schouten) and the agents running this plan.

## Goal

1. Move every container folder under `drafts/` to `apps/<name>/`, including every file inside it (`Dockerfile`, `docker-bake.hcl`, `settings.yaml`, `container-test.yaml`, `start.sh`, `draft.md`, `plan.md`, `urls.txt`, and anything else present).
2. Open one **draft PR** per container against `main`.
3. Wait for each PR's CI (`Pull Request` workflow) to finish and read the result.
4. Only where CI shows the image builds, runs and passes its tests:
   - mark the PR ready for review,
   - add the `automerge` label,
   - enable auto-merge with squash (`gh pr merge --auto --squash`).
5. Any container that fails CI is **ignored for this plan**. Its PR stays a draft, nothing is fixed, and it is listed in the final report.

## Order: easy first, then medium, then hard

Work tier by tier. Do not start a tier until the previous tier's PRs have all reached a final CI state.

| Tier | Containers |
| --- | --- |
| 1. easy | 184 |
| 2. medium | 232 |
| 3. hard | 244 |

Total: 663 container folders across the three tiers.

Within a tier, batch by 20 containers. Finish one batch (create, push, PR, CI result) before starting the next.

## Scope

- Only the per-container folders are moved: `drafts/<registry>/<tier>/<name>/`.
- The root files `drafts/package-report.md`, `drafts/progress.md` and `drafts/worklist.tsv` are not containers. They stay where they are.
- The registry folder name (`Docker Hub`, `GHCR`, `GHCR (linuxserver)`, `LSCR`, `Other registries`, `Quay`) is dropped.

## Naming: the plan.md name leads

The destination name comes from the first heading of each container's `plan.md`, not from the folder name. The heading has the form `# <name> (draft: <folder>) — implementation plan`, and the `Target: apps/<name>/` line in the header agrees with it.

Examples:
- folder `multus-cni` → plan name `crane` → destination `apps/crane/`
- folder `ollama` → plan name as written in its `plan.md` → destination `apps/<that name>/`

Duplicate folder names are ignored: two folders that share a name are handled as separate containers, each under its own plan.md name. The only stop condition is `apps/<plan name>/` already existing, which is checked before each move.

## Per-container procedure

Run for one container at a time. Use absolute paths throughout.

1. Read `<name>` from the first heading of the container's `plan.md` (see Naming). Confirm `apps/<name>` does not exist. Stop and report if it does.
2. Create branch `feat/<name>-from-drafts` from up-to-date `main`.
3. `git mv` the folder to `apps/<name>/`. Move all files, including the draft-only files. Do not edit their contents.
4. Commit with a Conventional Commit title and this trailer:

   ```text
   feat(<name>): add <name> image

   Co-Authored-By: Claude Haiku 5.5 <noreply@anthropic.com>
   ```

5. Push the branch and open a **draft** PR to `main`:
   - Title: `feat(<name>): add <name> image`.
   - Body: `.github/PULL_REQUEST_TEMPLATE.md`, every section and checkbox kept.
   - Only tick checkboxes that are true. "Built container locally" stays unticked, because no local build is done in this plan.
   - Notes section contains `🤖 This PR is AI generated.`
   - Notes section says the image was not built or tested locally and that CI is the only gate.
   - No "Generated with Claude Code" line. `AGENTS.md` rules this out and takes precedence over the attribution reminder.
6. Record PR number and URL in `docs/drafts-easy-first-progress.md` (created at the first batch).

## Waiting for CI and deciding

For each PR, wait for the `Pull Request` workflow (`.github/workflows/pull-request.yaml`) to finish:

- **Pass**: the build job for `<name>` succeeded and the container tests passed in the CI output. Then:
  1. `gh pr ready <number>`
  2. `gh pr edit <number> --add-label automerge`
  3. `gh pr merge <number> --auto --squash`
- **Fail, or no result**: leave the PR as a draft. Do not fix it. Record the failing job in the progress file and move on.

Read the CI output itself, not only the check status, before marking a PR ready.

Note: `.github/workflows/automerge.yaml` approves and merges PRs by `Crow-Control` once the `Pull Request` workflow completes. Only ready PRs can merge through it, so keeping failing PRs as drafts is what keeps them out.

## Limits and safety

- Do not sign the CLA for anyone. Tell the user the CLA link (`https://cla-assistant.io/trueforge-org/containerforge`) when the first PR is opened, and that the `license/cla` check shows status.
- Do not merge by hand. Auto-merge does the merge only after CI passes.
- Do not edit `apps/` contents beyond the move. No fixes, no version bumps, no downstream edits.
- If GitHub returns a rate-limit or secondary-limit error, pause the batch and resume after the limit clears. Do not retry in a tight loop.
- Do not touch `drafts/` root report files.
- Leave the existing `docs/drafts-to-apps-haiku-plan.md` and `docs/drafts-to-apps-workflow.md` alone. This plan does not depend on them.

## Delegation

- The moves and commits are mechanical. Use `haiku-bulk-edit` for the move-and-commit batches, giving it this plan and the exact tier list.
- PR bodies: `haiku-drafter` writes from the template, then the main agent checks the result before `gh pr create`.
- CI results are read by the main agent, since the pass/fail decision is the gate and must not be delegated without review.
- No local build or test runs. The build test protocol in `.github/instructions/build-test-protocol.instructions.md` is followed through CI only, and that is stated in every PR.

## Final report

At the end, report:

- counts per tier: moved, draft PR opened, marked ready and automerge-enabled, failed CI (stayed draft), not moved (stop conditions hit),
- the list of failing containers with their failing CI job,
- the mapping from folder name to plan.md name for every container,
- the CLA reminder.
