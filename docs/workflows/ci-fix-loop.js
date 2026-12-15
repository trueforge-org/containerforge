export const meta = {
  name: 'ci-fix-loop',
  description: 'Run the fix loop from docs/open-pr-ci-status.md over open PRs that add an app from porting/, polling CI status instead of blocking on --watch',
  whenToUse: 'To fetch CI, read logs, build and run on the remote Docker host, verify, commit, push and wait for CI for every open app PR.',
  phases: [
    { title: 'Porting', detail: 'create missing draft PRs (porting-draft-prs)' },
    { title: 'Refresh', detail: 'sync the status file with GitHub and pick the work list' },
    { title: 'Fix', detail: 'several PRs at once; each polls CI status until complete' },
    { title: 'Track', detail: 'incremental status-file updates as each worker finishes' },
  ],
}

// args (all optional):
//   { prs: [5534, ...],          only these PRs, in this order
//     limit: 10,                 at most this many PRs in this run
//     skipPorting: true,         do not run porting-draft-prs first
//     fixConcurrency: 12,        fix workers running at once
//     pollInterval: 30,          seconds between CI polls
//     dockerHost: "ssh://root@192.168.20.21:2222" }
const opts = args || {}
const DOC = 'docs/open-pr-ci-status.md'
const DOCKER_HOST = opts.dockerHost || 'ssh://root@192.168.20.21:2222'
const POLL_INTERVAL = opts.pollInterval || 30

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
      description: 'Section of the status file the row belongs in now, spelled exactly as its header, e.g. "retry", "failed - build", "success - Verified"',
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
log(`working on ${work.length} PRs, ${opts.fixConcurrency || 12} at a time, polling CI every ${POLL_INTERVAL}s`)

// --- helpers ---
const results = []
let recordChain = Promise.resolve()

// Track one result immediately: serializes all status-file writes through one tracker agent.
async function trackOne(r) {
  const ready = r.section === 'success - Verified' || r.section === 'success - Weak'
  recordChain = recordChain.then(async () => {
    await agent(
      `In /workspaces/containers on branch main, update ${DOC} with this one fix result, following "Keeping this file up to date" in that file:
${JSON.stringify(r, null, 2)}

Move PR #\${r.pr}'s row to the "\${r.section}" section (exactly one row per PR in the file), use that section's row format, replace the old notes with these notes, add the head sha and today's date (2026-12-15). \${r.unfixable ? 'Start the notes with "unfixable:".' : ''}
Fix the counts at the top so each equals its section's rows.
If the branch is not main, stop and return an error. git pull --ff-only, then commit only \${DOC} with "docs: update open PR CI status" and push to origin main.
\${ready ? 'Mark PR ready for review: gh pr ready \${r.pr}. Do not merge it.' : 'Do not change draft/ready state.'}
Return a short confirmation.`,
      { label: 'track #' + r.pr, phase: 'Track', effort: 'low', model: 'haiku' },
    )
    log('#' + r.pr + ' ' + r.app + ' tracked → ' + r.section + (ready ? ' (marked ready)' : ''))
  }, e => log('track #' + r.pr + ' failed: ' + e.message))
}

function pollCIState(pr) {
  return new Promise((resolve) => {
    let attempts = 0
    const maxAttempts = 60 // ~30 min at 30s
    function poll() {
      attempts++
      const { execSync } = require('child_process')
      let out
      try {
        out = execSync('gh pr checks ' + pr + ' --json state 2>/dev/null', { encoding: 'utf8', maxBuffer: 10*1024*1024 })
      } catch (e) {
        // gh command failed, retry
        if (attempts < maxAttempts) { setTimeout(poll, POLL_INTERVAL * 1000); return }
        resolve('UNKNOWN'); return
      }
      let checks
      try { checks = JSON.parse(out) } catch { resolve('UNKNOWN'); return }
      const states = checks.map(c => c.state)
      if (states.every(s => s === 'SUCCESS') && states.length > 0) {
        resolve('GREEN'); return
      }
      if (states.some(s => s in ('FAILURE','ERROR','CANCELLED','TIMED_OUT'))) {
        resolve('FAILING'); return
      }
      if (states.some(s => s in ('PENDING','REQUESTED')) || states.length === 0) {
        if (attempts < maxAttempts) { setTimeout(poll, POLL_INTERVAL * 1000); return }
        resolve('PENDING'); return
      }
      resolve('UNKNOWN'); return
    }
    poll()
  })
}

async function handle(item) {
  phase('Fix')
  let r
  try {
    r = await agent(
      `Run the fix loop in ${DOC} (section "Fix loop", steps 1 to 8) for PR #${item.pr} (${item.app}). It is in "${item.section}" now. Read that section and the instruction files it names first, and follow them exactly.

You are in your own git worktree, so check out the PR branch there (gh pr checkout ${item.pr}). Use the remote Docker host for every build and run:
  docker context create remote --docker "host=${DOCKER_HOST}" 2>/dev/null || true
  export DOCKER_CONTEXT=remote

Steps:
1. CI fetch: poll CI status until it completes (pass or fail). Do NOT wait indefinitely — if CI stays pending for more than 30 minutes, return section "still going".
2. If CI is green: check the Test job logs against \`container-test.yaml\` (step 5), then move to success - Verified / success - Weak / success - Issue per the verification method. Mark ready (\`gh pr ready <pr>\`) for Verified/Weak.
3. If CI is not green: find the first real error, fix it inside apps/${item.app}/ only (read the instruction files for each file type you touch), commit one Conventional Commit \`fix(${item.app}): <root cause>\`, push to the PR branch, then go back to step 1 and poll CI again.
4. Loop until CI is green or you have used 10 rounds. If CI is still running when you stop, return section "still going".
forgetool is not available locally. Check the container-test.yaml assertions by hand (step 5).
Clean up your containers and volumes. Do NOT edit ${DOC}. Return the row for it instead.`,
      { label: 'fix #' + item.pr + ' ' + item.app, phase: 'Fix', schema: RESULT_SCHEMA, isolation: 'worktree', model: 'haiku' },
    )
  } catch (e) {
    r = null
  }
  if (!r) {
    r = { pr: item.pr, app: item.app, section: item.section, notes: 'Fix agent failed or was skipped; state unchanged.' }
  }
  results.push(r)
  await trackOne(r)
  log('#' + r.pr + ' ' + r.app + ' fix done → ' + r.section)
}
async function worker() {
  while (next < work.length) await handle(work[next++])
}
let next = 0
await Promise.all(Array.from({ length: Math.min(opts.fixConcurrency || 12, work.length) }, worker))

// Final CI re-check loop: any PR still "still going" after all workers, re-check once.
const stillGoing = results.filter(r => r.section === 'still going')
if (stillGoing.length) {
  log('re-checking CI for ' + stillGoing.length + ' PRs still going')
  const recheckResults = []
  let next2 = 0
  async function recheckOne(item) {
    const r = await agent(
      `Re-check CI for PR #${item.pr} (${item.app}) in /workspaces/containers on branch main.
Poll CI status with \`gh pr checks <pr> --json state\` until CI completes (pass or fail).
If CI is now green: check Test job logs against container-test.yaml, move to success - Verified / success - Weak / success - Issue per the verification method, mark ready (gh pr ready <pr>) for Verified/Weak.
If CI still fails with a real error: fix it inside apps/${item.app}/ only, commit one Conventional Convention fix(${item.app}): <root cause>, push, then poll CI again once. Return "still going" if it still fails after this.
If CI still running when you stop: return section "still going".
Do NOT edit ${DOC}. Return the row for it instead.`,
      { label: 'recheck #' + item.pr, phase: 'Fix', schema: RESULT_SCHEMA, isolation: 'worktree', model: 'haiku' },
    )
    results.push(r)
    await trackOne(r)
    log('recheck #' + r.pr + ' ' + r.app + ' → ' + r.section)
  }
  async function recheckWorker() {
    while (next2 < stillGoing.length) await recheckOne(stillGoing[next2++])
  }
  await Promise.all(Array.from({ length: Math.min(12, stillGoing.length) }, recheckWorker))
}

phase('Track')
await recordChain
log('tracker: all results tracked incrementally')

const bySection = {}
for (const r of results) bySection[r.section] = (bySection[r.section] || 0) + 1
return { bySection, results }
