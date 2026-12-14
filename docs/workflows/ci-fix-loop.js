export const meta = {
  name: 'ci-fix-loop',
  description: 'Run the fix loop from docs/open-pr-ci-status.md over open PRs that add an app from porting/, one PR at a time, updating the status file after each',
  whenToUse: 'To fetch CI, read logs, build and run on the remote Docker host, verify, commit, push and wait for CI for every open app PR.',
  phases: [
    { title: 'Porting', detail: 'create missing draft PRs (porting-draft-prs)' },
    { title: 'Refresh', detail: 'sync the status file with GitHub and pick the work list' },
    { title: 'Fix', detail: 'several PRs at once, each in its own worktree' },
    { title: 'Record', detail: 'update docs/open-pr-ci-status.md after each PR' },
  ],
}

// args (all optional):
//   { prs: [5534, ...],          only these PRs, in this order
//     limit: 10,                 at most this many PRs in this run
//     skipPorting: true,         do not run porting-draft-prs first
//     dockerHost: "ssh://root@192.168.20.21:2222" }
const opts = args || {}
const DOC = 'docs/open-pr-ci-status.md'
const DOCKER_HOST = opts.dockerHost || 'ssh://root@192.168.20.21:2222'

const WORK_SCHEMA = {
  type: 'object',
  properties: {
    work: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          pr: { type: 'number' },
          app: { type: 'string' },
          section: { type: 'string' },
        },
        required: ['pr', 'app', 'section'],
      },
    },
  },
  required: ['work'],
}

const RESULT_SCHEMA = {
  type: 'object',
  properties: {
    pr: { type: 'number' },
    app: { type: 'string' },
    section: {
      type: 'string',
      description: 'Section of the status file the row belongs in now, spelled exactly as its header, e.g. "retry", "failed - run", "success - Verified"',
    },
    sha: { type: 'string', description: 'Short head sha after the last push' },
    rounds: { type: 'number' },
    unfixable: { type: 'boolean' },
    notes: {
      type: 'string',
      description: 'Row notes: what was fixed, what was verified locally, CI result, what was not tested and why',
    },
  },
  required: ['pr', 'app', 'section', 'notes'],
}

if (!opts.skipPorting) {
  phase('Porting')
  try {
    const p = await workflow({ scriptPath: 'docs/workflows/porting-draft-prs.js' }, {})
    log(`porting: ${p.created.length} draft PRs created, ${p.failed.length} failed`)
  } catch (e) {
    log(`porting-draft-prs did not run: ${e.message}. Continuing with existing PRs.`)
  }
}

phase('Refresh')
const refreshed = await agent(
  `In /workspaces/containers on branch main, bring ${DOC} in line with GitHub, following "Keeping this file up to date" in that file:
- git pull --ff-only first. If the branch is not main, stop and return an empty work list.
- Only PRs whose head branch starts with \`porting-add-\` are in scope. List them with: gh pr list --state open --limit 500 --json number,title,headRefName,isDraft --jq '.[] | select(.headRefName | startswith("porting-add-"))'
- Add a row to "new" for every in-scope PR without a row. Ignore every other PR, whatever its title: never add it to the work list, and remove any row it has in ${DOC}.
- Move rows of PRs that were merged or closed to merged / closed (duplicate) / closed (not merged).
- Fix the counts at the top. Commit only ${DOC} with "docs: update open PR CI status" and push, if anything changed.
Then return the work list: every PR that is not in a final state, in the section order given under "Which PRs to work on" in ${DOC}.
${opts.prs ? `Return only these PRs, in this order: ${JSON.stringify(opts.prs)}.` : ''}
Do not fix, build or test anything.`,
  { label: 'refresh status file', phase: 'Refresh', schema: WORK_SCHEMA, effort: 'low', model: 'haiku' },
)

let work = refreshed.work
if (opts.limit && work.length > opts.limit) {
  log(`${work.length} PRs to work on; limit ${opts.limit} applies, ${work.length - opts.limit} left for a later run`)
  work = work.slice(0, opts.limit)
}
log(`working on ${work.length} PRs, ${opts.fixConcurrency || 64} at a time`)

// The user permitted parallel PRs (up to opts.concurrency at once, default 12). Each PR has its own worktree and
// <app>-probe container names. Recording is serialized because every record agent pushes to main.
const results = []
let recordChain = Promise.resolve()
let next = 0
async function handle(item) {
  phase('Fix')
  let r
  try {
    r = await agent(
      `Run the fix loop in ${DOC} (section "Fix loop", steps 1 to 8) for PR #${item.pr} (${item.app}). It is in "${item.section}" now. Read that section and the instruction files it names first, and follow them exactly.

You are in your own git worktree, so check out the PR branch there (gh pr checkout ${item.pr}). Use the remote Docker host for every build and run:
  docker context create remote --docker "host=${DOCKER_HOST}" 2>/dev/null || true
  export DOCKER_CONTEXT=remote
forgetool is not available locally. Check the container-test.yaml assertions by hand, as step 5 describes.

Loop until CI is green or you have used 10 rounds. Commit and push each fix to the PR branch only. Never merge, close or force-push. Clean up your containers and volumes.
Delegate to Haiku sub-agents as much as reasonably possible: haiku-triage for reading CI logs and for every test, lint and validation run, haiku-lookup for read-only questions, haiku-drafter for commit text. Do the debugging and fixing yourself.
Do NOT edit ${DOC}. Return the row for it instead. If CI is still running when you stop, return section "still going".`,
      { label: `fix #${item.pr} ${item.app}`, phase: 'Fix', schema: RESULT_SCHEMA, isolation: 'worktree', model: 'haiku' },
    )
  } catch (e) {
    r = null
  }
  if (!r) {
    r = { pr: item.pr, app: item.app, section: item.section, notes: 'Fix agent failed or was skipped; state unchanged.' }
  }
  results.push(r)

  const ready = r.section === 'success - Verified' || r.section === 'success - Weak'
  const rec = () => agent(
    `In /workspaces/containers on branch main, update the row for PR #${r.pr} (${r.app}) in ${DOC}, following "Keeping this file up to date" in that file:
${JSON.stringify(r, null, 2)}
Move the row to the "${r.section}" section (exactly one row per PR in the file), and use that section's row format. Replace the old notes with these notes, adding the head sha and today's date. ${r.unfixable ? 'Start the notes with "unfixable:".' : ''}
Fix the counts at the top. If the branch is not main, stop and return an error. git pull --ff-only, then commit only ${DOC} with "docs: update open PR CI status" and push to origin main.
${ready ? `The PR is now in "${r.section}", so mark it ready for review: gh pr ready ${r.pr}. Do not merge it.` : 'Do not change the draft or ready state of the PR.'}`,
    { label: `record #${r.pr}`, phase: 'Record', effort: 'low', model: 'haiku' },
  )
  recordChain = recordChain.then(rec).then(() => { phase('Record'); log(`#${r.pr} ${r.app} → ${r.section}${ready ? ' (marked ready)' : ''}`) }, e => log(`record #${r.pr} failed: ${e.message}`))
}
async function worker() {
  while (next < work.length) await handle(work[next++])
}
await Promise.all(Array.from({ length: Math.min(opts.fixConcurrency || 64, work.length) }, worker))
await recordChain

const bySection = {}
for (const r of results) bySection[r.section] = (bySection[r.section] || 0) + 1
return { bySection, results }
