# drafts-to-apps workflow files

The files that run the plan in [`../drafts-to-apps-workflow.md`](../drafts-to-apps-workflow.md).

| File | What it is |
| --- | --- |
| `drafts-to-apps-rolling.workflow.js` | The Claude Code Workflow script (rolling window, parallel builds on the remote Docker daemon, continuous CI polling, retest stage, Haiku/Sonnet split). |
| `make-rows.py` | Builds the script's `args` (`{window, rows}`) from `drafts/worklist.tsv`. |
| `restore-remote-docker.sh` | Restores the SSH setup and the Docker tunnel after a container rebuild. Expects the key and config in `/config/.claude/ssh/`. |

## Run it

1. Do the restart checklist in the main doc (SSH, tunnel, `gh`, baseline, Ubuntu base image).
2. Create the `args`: `python3 -I docs/drafts-to-apps/make-rows.py 60 12 retest=<app>:<pr>,...`
3. In Claude Code, call the `Workflow` tool with `scriptPath` set to the script (copy it into the session's workflow scripts folder first if needed) and `args` set to that JSON. Starting it counts as the operator's approval to push branches and open PRs.

The script needs the permission rules in `.claude/settings.local.json` (git, gh, docker, forgetool, test tools), the `automerge` label, and the `Approve port PRs` workflow on `main`. No secrets are stored in these files; the SSH private key stays in `/config/.claude/ssh/`.
