export const meta = {
  name: 'drafts-to-apps-rolling',
  description: 'Rolling window of 12: port drafts to apps/<app>, parallel builds, continuous CI polling, refill on final status',
  phases: [{ title: 'Prepare' }, { title: 'Run' }, { title: 'Report' }],
}

// args: { rows: [{folder,difficulty,target,primary,stage?,pr?,rounds?,active?}], window=12 (fixed), maxContainers=Infinity, maxRounds=10 }
// rows with stage:'ci' are earlier containers already waiting for CI; they go first and skip setup/build.

const WINDOW = 12            // at most 12 open containers
const MAX_AGENTS = 12        // at most 12 agents running at the same time (enforced here by a semaphore)
const MAX_ROUNDS = args?.maxRounds || 10
const MAX_CONTAINERS = args?.maxContainers || Infinity
const BUDGET = { easy: 3600, medium: 7200, hard: 10800, 'very-hard': 14400 }
const REPO = '/workspaces/containers'
const AGENT_LIMIT = 1000, RESERVE = 30 * WINDOW

const TIMED = { startedAt: { type: 'number' }, endedAt: { type: 'number' } }
const SETUP = { type: 'object', properties: { ok: { type: 'boolean' }, pr: { type: 'number' }, notes: { type: 'string' }, ...TIMED }, required: ['ok', 'pr', 'startedAt', 'endedAt'] }
const FIN = { type: 'object', properties: { ok: { type: 'boolean' }, ready: { type: 'boolean' }, notes: { type: 'string' }, ...TIMED }, required: ['ok', 'startedAt', 'endedAt'] }
const STEP = { type: 'object', properties: { ok: { type: 'boolean' }, notes: { type: 'string' }, ...TIMED }, required: ['ok', 'startedAt', 'endedAt'] }
const ROUND = { type: 'object', properties: { green: { type: 'boolean' }, failedStep: { type: 'string' }, command: { type: 'string' }, errorLines: { type: 'string' }, logTail: { type: 'string' }, ...TIMED }, required: ['green', 'startedAt', 'endedAt'] }
const CI = { type: 'object', properties: { results: { type: 'array', items: { type: 'object', properties: { pr: { type: 'number' }, state: { type: 'string', enum: ['green', 'pending', 'real failure', 'infra noise', 'unverified'] }, summary: { type: 'string' } }, required: ['pr', 'state'] } } }, required: ['results'] }
const SKIP = { type: 'object', properties: { skip: { type: 'array', items: { type: 'object', properties: { target: { type: 'string' }, reason: { type: 'string' } }, required: ['target', 'reason'] } } }, required: ['skip'] }

const VERIFY = { type: 'object', properties: { state: { type: 'string', enum: ['verified', 'pending', 'failed', 'unverified'] }, summary: { type: 'string' }, ...TIMED }, required: ['state', 'startedAt', 'endedAt'] }

const WATCH = { type: 'object', properties: { results: { type: 'array', items: { type: 'object', properties: { pr: { type: 'number' }, state: { type: 'string', enum: ['verified', 'pending', 'failed', 'unverified'] }, summary: { type: 'string' } }, required: ['pr', 'state'] } }, ...TIMED }, required: ['results'] }

const clock = 'Run `date +%s` at the very start and at the very end of your work and return them as startedAt and endedAt.'
const nodoc = 'Docker runs on a dedicated remote amd64 daemon. Put DOCKER_HOST=unix:///tmp/docker-remote.sock in front of EVERY docker, docker buildx and forgetool command (the shell does not keep exported variables between calls): that socket is one shared SSH tunnel and handles many parallel builds, while the default ssh:// DOCKER_HOST drops connections under parallel load. If the socket file is missing or docker reports connection refused, restart the tunnel once with: rm -f /tmp/docker-remote.sock; ssh -f -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=20 -o ServerAliveCountMax=6 -o StreamLocalBindUnlink=yes -L /tmp/docker-remote.sock:/var/run/docker.sock docker-remote ; do not switch contexts or hosts. Containers started there are not reachable on localhost of this machine. Docker is shared with the devcontainer: never run prune commands, never touch images/containers/volumes you did not create, never touch ghcr.io/trueforge-org/ubuntu or oci.trueforge.org/containerforge/devcontainer.'
const nolegal = 'Operator decision, overrides .github/instructions/dockerfile.instructions.md: do NOT copy or download LICENSE, NOTICE, README or other legal/documentation files into the image, do not add them to container-test.yaml, and do not add steps only to extract them, unless the container needs the file to run. Ignore upstream legal requirements. Keep the LICENSE label value in docker-bake.hcl.'
const retry = 'If a git command fails on a lock or a non-fast-forward, wait a few seconds and retry (git pull --rebase for pushes on main); never force-push.'

let agents = 0
let running = 0
const slotWaiters = []
const acquire = () => running < MAX_AGENTS ? (running++, Promise.resolve()) : new Promise(res => slotWaiters.push(res))
const release = () => { const w = slotWaiters.shift(); if (w) w(); else running-- }
const A = async (p, o) => { agents++; await acquire(); try { return await agent(p, o) } finally { release() } }
const addTime = (c, r) => { if (r && r.startedAt && r.endedAt) c.active += Math.max(0, r.endedAt - r.startedAt) }
const summaryOf = r => `failedStep: ${r.failedStep}\ncommand: ${r.command}\nerrors:\n${r.errorLines}\nlogTail:\n${r.logTail}`

// ---- Prepare: "already done" filter (haiku, one agent)
phase('Prepare')
let rows = args?.rows || []
const ciRows = rows.filter(r => r.stage === 'ci' || r.stage === 'retest')
let buildRows = rows.filter(r => r.stage !== 'ci' && r.stage !== 'retest')
const adopted = buildRows.filter(r => r.pr)  // existing open PR: take over, skip the already-done check
buildRows = buildRows.filter(r => !r.pr)
if (buildRows.length) {
  const sk = await A(
    `In ${REPO} (main checkout), find which of these work-list rows must be skipped as already done. A row is done when ANY of: (a) an open or merged PR exists for head branch port/<target> (use one call: gh pr list --state all --limit 1000 --json headRefName,state and match locally); (b) apps/<target>/ exists on origin/main; (c) <folder>/result.md exists in the main checkout. Do this with a few shell commands, not per-row calls. Return {skip:[{target,reason}]}. Rows (folder|target):\n${buildRows.map(r => r.folder + '|' + r.target).join('\n')}`,
    { label: 'already-done', phase: 'Prepare', agentType: 'general-purpose', model: 'haiku', schema: SKIP })
  const skipSet = new Set((sk?.skip || []).map(s => s.target))
  log(`already done: ${skipSet.size} rows skipped`)
  buildRows = buildRows.filter(r => !skipSet.has(r.target))
}
const queue = [...ciRows, ...adopted, ...buildRows]
let started = 0
const all = []

const mk = r => ({ ...r, app: r.target, active: r.active || 0, rounds: r.rounds || 0, status: r.stage === 'ci' ? 'ci-pending' : 'open', pr: r.pr || 0, notes: '', wt: `${REPO}/.worktrees/${r.target}` })

// ---- CI poller (shared, continuous)
const waiting = new Set()      // containers waiting for a CI verdict
let wake = null, pollerDone = false, polls = 0
const poke = () => { if (wake) { const w = wake; wake = null; w() } }
function waitCI(c) { return new Promise(res => { c.resolve = res; waiting.add(c); poke() }) }

async function poller() {
  while (!pollerDone) {
    if (!waiting.size) { await new Promise(r => { wake = r }); continue }
    polls++
    const pend = [...waiting]
    const res = await A(
      `Check CI for PRs ${pend.map(c => '#' + c.pr).join(', ')}. For each PR consider ONLY the checks of its current head commit (gh pr view <pr> --json headRefOid; gh pr checks <pr>); if no checks exist yet for that head, it is pending. Judge EVERY check on the head EXCEPT two: ignore GitGuardian Security Checks and license/cla entirely (a pending or failed one of those never changes the verdict). All others count, in particular Build Success, every Build/Test job and 'Validate container-test.yaml' (the container-test lint): if any of them failed, the state is failed (not green, not verified), and if any is still running it is pending.  Poll quietly: every 60 seconds run gh pr checks for each (never --watch), print nothing until some PR changes to green (every required check has passed or is skipped, including Build Success) or has a failed check, or 8 minutes pass. Then return one result per PR: green | pending | real failure | infra noise. For a failure, run gh run view <run-id> --log-failed --job <job-id> and put only the first error lines and last 50 log lines in summary. Infra noise = registry rate limit, runner lost, cache, attestation.  For a PR whose checks are all green do NOT trust the mark: read the Build <app> job logs (gh run view <run-id> --log --job <job-id>, grep, never return full logs) and confirm for BOTH linux/amd64 and linux/arm64 that the image was built, the container started and became ready, and the container-test.yaml checks (forgetool: readiness waits, tcp/http/file checks, runner tests) really executed and the Test step concluded success (forgetool prints no 'N passed' count, so do NOT require one; a skipped or missing test step, continue-on-error, or a Test job that did not run is NOT acceptable). Return green only when that is shown; if the checks are green but this is not shown return 'unverified' with what is missing.`,
      { label: `ci-poll#${polls}`, phase: 'Run', agentType: 'haiku-triage', schema: CI })
    if (!res) continue
    for (const x of res.results) {
      const c = pend.find(p => p.pr === x.pr)
      if (c && x.state !== 'pending' && waiting.has(c)) { waiting.delete(c); c.resolve(x) }
    }
  }
}


// ---- Watcher: while containers do local work (setup, implement, retest-prep, fix, build/test), check their PRs' CI every ~5 minutes.
// A verified-green PR sets c.ciOk and cancels the wait on a running local test round. The epoch guards against stale results after a new push.
let wake2 = null
const poke2 = () => { if (wake2) { const w = wake2; wake2 = null; w() } }
async function watcher() {
  while (!pollerDone) {
    const work = all.filter(c => c.pr && c.status === 'open')
    if (!work.length) { await new Promise(r => { wake2 = r }); continue }
    const snap = work.map(c => ({ c, e: c.epoch || 0 }))
    const res = await A(
      `First run sleep 300. Then, for each of these PRs, check CI for the CURRENT head commit only (gh pr view <pr> --json headRefOid; gh pr checks <pr>); do not wait for pending checks. Judge EVERY check on the head EXCEPT two: ignore GitGuardian Security Checks and license/cla entirely (a pending or failed one of those never changes the verdict). All others count, in particular Build Success, every Build/Test job and 'Validate container-test.yaml' (the container-test lint): if any of them failed, the state is failed (not green, not verified), and if any is still running it is pending.  For a PR whose required checks (including Build Success) have all passed, do not trust the green mark: read the Build <app> job logs (gh run view <run-id> --log --job <job-id>, grep, never return full logs) and confirm for BOTH linux/amd64 and linux/arm64 that the image was built, the container started and became ready, and the container-test.yaml checks (forgetool: readiness waits, tcp/http/file checks, runner tests) really executed and the Test step concluded success (forgetool prints no 'N passed' count, so do NOT require one; a skipped or missing test step, continue-on-error, or a Test job that did not run is NOT acceptable). Return one result per PR: verified | pending | failed | unverified, with a one-line summary (evidence, or the first error lines). ${clock}
PRs (pr|app): ${snap.map(x => x.c.pr + '|' + x.c.app).join(', ')}`,
      { label: 'ci-watch', phase: 'Run', agentType: 'haiku-triage', schema: WATCH })
    if (!res) continue
    for (const x of res.results) {
      const m = snap.find(y => y.c.pr === x.pr)
      if (!m || x.state !== 'verified' || (m.c.epoch || 0) !== m.e || m.c.status !== 'open') continue
      m.c.ciOk = true; m.c.ciOkSummary = x.summary || ''
      if (m.c.onOk) m.c.onOk()
    }
  }
}

// ---- Final status bookkeeping (progress committed to main every 5 final statuses)
let finals = 0, progressRunning = Promise.resolve()
function noteFinal() {
  finals++
  if (finals % 5 === 0) commitProgress('periodic')
}
function commitProgress(why) {
  progressRunning = progressRunning.then(() => A(
    `In the main checkout ${REPO} (branch main) update drafts/progress.md (one line per container: app, difficulty, PR URL https://github.com/trueforge-org/containerforge/pull/<pr>, status, rounds, active time, last error/notes) and the status/pr/rounds/notes columns of drafts/worklist.tsv (match on target) from this JSON. Then git add drafts/progress.md drafts/worklist.tsv and every untracked drafts/**/result.md, commit "chore(drafts): update progress", git pull --rebase origin main, git push origin main. ${retry}
${JSON.stringify(all.map(c => ({ app: c.app, difficulty: c.difficulty, pr: c.pr, status: c.status, rounds: c.rounds, activeSeconds: c.active, notes: c.notes })))}`,
    { label: `progress(${why})`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: STEP }))
}

// ---- Steps
async function abandon(c, status, why, lastSummary) {
  c.status = status; c.notes = why
  const r = await A(
    `In ${REPO} (main checkout, branch main). Container "${c.app}" (draft ${c.folder}, PR #${c.pr}, branch port/${c.app}, worktree ${c.wt}) is abandoned with status ${status}: ${why}. ${clock}
1. In the worktree ${c.wt}: if there are uncommitted changes, commit them as "fix(${c.app}): wip ${status}" and push to origin port/${c.app}. Never force-push. ${retry}
2. In the MAIN checkout write ${c.folder}/result.md (the draft folder still exists on main) with: app, target folder, PR URL, branch; status ${status}, active seconds ${c.active}, rounds ${c.rounds}; last failing step/command/first error lines from the summary below; what was done (one line per commit: git -C ${c.wt} log --oneline origin/main..HEAD); what looks wrong; suspected cause and next steps; open/UNVERIFIED points from plan.md. Do NOT commit it (the progress commit does) and do NOT put it on the port branch.
3. gh pr comment ${c.pr} with a short summary and the result.md path; then gh pr close ${c.pr}.
4. Clean-up A, from the main checkout: imgs=$(docker images -a -q --filter "label=org.trueforge.drafts-to-apps=${c.app}" | sort -u); remove exited containers whose ancestor is one of them Also match leftovers without the label: images named exactly ${c.app}:<tag> (no registry prefix) and any container (running or not) whose image is one of this app's images, e.g. started by test tools; stop and remove those containers by their exact names, then remove the images, no -f.; docker rm -f ${c.app}-probe; docker volume rm ${c.app}-probe-config (ignore errors); docker rmi each image id (no -f) unless its id is in /config/.claude/drafts-to-apps-state/images.txt; docker buildx rm --force drafts-to-apps-${c.app} (only this container's own builder); git worktree remove --force .worktrees/${c.app}. ${nodoc}
Last failure summary:\n${lastSummary || '(none)'}`,
    { label: `abandon:${c.app}`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: STEP })
  addTime(c, r)
  noteFinal()
}


// ---- CI shortcut: when the PR's CI is green for its current head, Haiku checks the logs prove the tests really ran and passed.
// 'verified' => skip further local testing. Used before every local round and before marking ready.
async function ciVerify(c) {
  if (!c.pr) return { state: 'pending' }
  if (c.ciOk) return { state: 'verified', summary: 'watcher: ' + (c.ciOkSummary || '') }
  const v = await A(
    `Check CI for PR #${c.pr} (branch port/${c.app}) in ${REPO}. Use only the checks of the CURRENT head commit (gh pr view ${c.pr} --json headRefOid; gh pr checks ${c.pr}). Do not wait. ${clock}
- Judge EVERY check on the head EXCEPT two: ignore GitGuardian Security Checks and license/cla entirely (a pending or failed one of those never changes the verdict). All others count, in particular Build Success, every Build/Test job and 'Validate container-test.yaml' (the container-test lint): if any of them failed, the state is failed (not green, not verified), and if any is still running it is pending. If no checks exist for that head, or any required check (including Build Success) is still running or pending: state=pending.
- If any check failed: state=failed, summary = first error lines and last 50 log lines of the failed job (gh run view <run-id> --log-failed --job <job-id>).
- If all required checks passed: do NOT trust the green mark alone. Fetch the logs of the Build ${c.app} jobs (gh run view <run-id> --log --job <job-id>, grep, never return the full log) and confirm for BOTH linux/amd64 and linux/arm64: the image was really built, the container actually started and became ready, and the container-test.yaml checks (forgetool: readiness waits, tcp/http/file checks, runner tests) really executed and the Test step concluded success (forgetool prints no 'N passed' count, so do NOT require one; a skipped or missing test step, continue-on-error, or a Test job that did not run is NOT acceptable). If all of that is shown: state=verified, summary = one line with the evidence per architecture. If the checks are green but the tests did not provably run or pass: state=unverified, summary = what is missing.`,
    { label: `ci-verify:${c.app}`, phase: 'Run', agentType: 'haiku-triage', schema: VERIFY })
  if (!v) return { state: 'pending' }
  addTime(c, v)
  return v
}

async function fixRounds(c, firstSummary) {
  let summary = firstSummary
  while (c.rounds < MAX_ROUNDS) {
    if (c.active >= BUDGET[c.difficulty]) { await abandon(c, 'timed-out', 'time budget used up', summary); return false }
    const cv = await ciVerify(c)
    if (cv.state === 'verified') { c.notes += ' CI verified (tests ran and passed on both architectures), local testing skipped: ' + (cv.summary || ''); c.skipLocal = true; c.ciOkSummary = cv.summary; return true }
    if (cv.state === 'failed' && !summary) summary = cv.summary
    if (summary) {
      // Haiku first for the first fix round, unless the implement step was already Haiku (then escalate to Sonnet)
      const fixModel = (c.fixCount || 0) === 0 && !c.implHaiku ? 'haiku' : 'sonnet'
      c.fixCount = (c.fixCount || 0) + 1
      if (c.implHaiku && c.fixCount === 1) c.notes += ' [haiku-implement needed a fix: escalated to sonnet]'
      const f = await A(
        `Fix container "${c.app}" in worktree ${c.wt} (branch port/${c.app}, PR #${c.pr}). Work only inside apps/${c.app}/ there. ${clock}
Latest build/test/CI failure summary (the full log is not available):
${summary}
Run git log --oneline origin/main..HEAD to see earlier rounds. ${nolegal} Find the real root cause, make the smallest fix, never weaken a test assertion. Follow the matching .github/instructions rule files for files you edit. Be careful not to bake environment-only workarounds into the image: 'Function not implemented'/ENOSYS errors from tar or similar mean QEMU emulation of a non-native platform, not an image bug; do not work around them in the image. Do not build or run. If you are not sure of the root cause, say so in notes and set ok=false instead of guessing. Commit "fix(${c.app}): <root cause>" and git push (never force). ${retry}`,
        { label: `fix:${c.app}#${c.rounds}[${fixModel}]`, phase: 'Run', model: fixModel, schema: STEP })
      addTime(c, f); c.epoch = (c.epoch || 0) + 1; c.ciOk = false
    }
    c.rounds++
    const testP = A(
      `Run the build/test protocol for app "${c.app}" from worktree ${c.wt}. Do NOT fix anything. ${clock} ${nodoc}
Steps in order from ${c.wt}/apps/${c.app}; stop at the first failing step:
1. docker buildx bake --print (check that the image-all/default targets declare BOTH linux/amd64 and linux/arm64, and that the Dockerfile maps TARGETARCH to the right upstream download and checksum for both architectures; fail this step if one architecture is not supported)
2. First run: docker buildx inspect drafts-to-apps-${c.app} >/dev/null 2>&1 || docker buildx create --name drafts-to-apps-${c.app} --driver docker-container  (this container has its own builder because other containers build at the same time). <native> is the host's own platform: run docker info --format '{{.Architecture}}' (the Docker daemon is a remote amd64 host, reached through the default docker context 'remote'; do NOT use uname -m of the local machine) and use linux/amd64 for x86_64 or linux/arm64 for aarch64. NEVER build a non-native platform locally: QEMU emulation breaks things like tar (errors such as 'Function not implemented'/ENOSYS) and these are not image bugs. If you see such emulation errors on a native build, report them as an environment problem in errorLines. Then: docker buildx bake --builder drafts-to-apps-${c.app} --set image-local.platform=<native>  --set image-local.labels.org.trueforge.drafts-to-apps=${c.app} image-local (the image must be loaded locally; check the bake file's image-local target)
3. docker run --read-only --tmpfs /tmp:rw,exec -d --name ${c.app}-probe with a NEW empty volume ${c.app}-probe-config mounted at /config; wait for startup, read logs, and judge them against the success criteria in .github/instructions/build-test-protocol.instructions.md (including any database-dependent exception it describes). Then always docker rm -f ${c.app}-probe and docker volume rm ${c.app}-probe-config.
4. forgetool containers test --image <image>:<version> --config ./apps/${c.app}/container-test.yaml (from the worktree root)
Return green=true only if all pass. Otherwise failedStep, command, first error lines and at most the last 50 log lines. Never return full logs.`,
      { label: `test:${c.app}#${c.rounds}`, phase: 'Run', agentType: 'haiku-triage', schema: ROUND })
    const okP = new Promise(res => { c.onOk = () => res('ci'); if (c.ciOk) res('ci') })
    const first = await Promise.race([testP, okP])
    c.onOk = null
    if (first === 'ci') { c.notes += ' CI verified by watcher during a local round, local test cancelled: ' + (c.ciOkSummary || ''); c.skipLocal = true; return true }
    const r = first
    if (!r) { summary = 'test agent died'; continue }
    addTime(c, r)
    if (r.green) return true
    summary = summaryOf(r)
  }
  await abandon(c, 'unfixable', `${MAX_ROUNDS} rounds used`, summary)
  return false
}

async function cleanupB(c) {
  const r = await A(
    `Clean-up B for "${c.app}" after the PR was marked ready. Run from ${REPO} (main checkout). ${clock} ${nodoc}
imgs=$(docker images -a -q --filter "label=org.trueforge.drafts-to-apps=${c.app}" | sort -u); remove exited containers whose ancestor is one of them Also match leftovers without the label: images named exactly ${c.app}:<tag> (no registry prefix) and any container (running or not) whose image is one of this app's images, e.g. started by test tools; stop and remove those containers by their exact names, then remove the images, no -f.; docker rm -f ${c.app}-probe and docker volume rm ${c.app}-probe-config (ignore errors); docker rmi each image id (no -f), skipping ids listed in /config/.claude/drafts-to-apps-state/images.txt; docker buildx rm --force drafts-to-apps-${c.app} (only this container's own builder; never the default builder or any other builder); git worktree remove --force .worktrees/${c.app}.
Then verify: no image with the label remains, ghcr.io/trueforge-org/ubuntu is still in docker images, and every id in /config/.claude/drafts-to-apps-state/{images,containers,volumes}.txt still exists. If a baseline object is missing, set ok=false and say so in notes; otherwise ok=true.`,
    { label: `cleanup:${c.app}`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: STEP })
  addTime(c, r)
  if (r && !r.ok) { c.notes += ' CLEANUP PROBLEM: ' + r.notes; stopAll = true }
}

// ---- Final step, ONE agent, only after CI for the head is verified (tests ran and passed on both architectures):
// remove the draft notes, push, update the PR body, mark ready, automerge label + auto-merge. The notes are not app files, so the verified result still holds; the PR is then done.
async function finalize(c) {
  const f = await A(
    `Final step for PR #${c.pr} (worktree ${c.wt}, branch port/${c.app}, app ${c.app}). CI for the current head is ALREADY verified (image built, container started, tests ran and passed on linux/amd64 and linux/arm64): ${c.ciOkSummary || c.notes || ''}. Do it all in this one go, in order. ${clock} ${retry}
1. In the worktree: git rm -r the draft notes inside apps/${c.app}/ (draft.md, plan.md, context/, urls.txt, whichever exist; read plan.md first or via git show for the summary). If any existed: commit "chore(${c.app}): remove draft notes" and git push (never force). If none exist, push nothing.
2. Update the PR body (gh pr edit ${c.pr} --body-file ...): keep all template sections; add a short plan summary (version, sources, open questions); keep "🤖 This PR is AI generated." in Notes and the Claude Code line at the end. Say that the image and tests were verified from the CI logs of both architectures${c.skipLocal ? ' and were NOT run locally; leave "Built container locally" and "Ran container tests" unchecked' : '; check "Built container locally", "Ran container tests" and "Checked container logs for errors" (they passed locally on the host native platform only)'}. Implementer notes: ${c.implNotes || 'none'}.
3. Make the PR mergeable: gh pr view ${c.pr} --json mergeStateStatus,mergeable. If it is DIRTY/CONFLICTING, in the worktree run git fetch origin main && git merge origin/main (a merge commit, never rebase or force-push), resolve conflicts under drafts/ by keeping the deletion of this app's draft folder (git rm), never touch other files, commit and git push. If the conflict is anywhere else, stop and return ok=false with the files in notes.
4. FIRST add the label: gh pr edit ${c.pr} --add-label automerge (the existing label, never create labels) and confirm it with gh pr view ${c.pr} --json labels. THEN gh pr ready ${c.pr} and confirm it is no longer a draft. THEN run gh pr merge ${c.pr} --auto --squash (never merge now, never --admin) and confirm with gh pr view ${c.pr} --json autoMergeRequest that auto-merge is enabled; if it is not, say why in notes (the label-driven automerge workflow still merges it). A PR must never end up ready without the automerge label: before returning, re-check both with gh pr view ${c.pr} --json isDraft,labels and fix whatever is missing.
Return ok=false only if the push, the label or gh pr ready failed. Change no other files.`,
    { label: `finalize:${c.app}`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: STEP })
  addTime(c, f)
  if (f && f.ok) { c.status = 'ready'; await cleanupB(c); noteFinal(); return true }
  c.notes += ' finalize failed: ' + ((f && f.notes) || ''); return false
}

let stopAll = false

async function run(c) {
  // CI shortcut first: an existing PR whose CI is already green and verified skips setup, implement, retest-prep and the local loop
  if (c.pr && c.stage !== 'ci') {
    const pre = await ciVerify(c)
    if (pre.state === 'verified') { c.skipLocal = true; c.notes += ' CI verified at start, local work skipped: ' + (pre.summary || '') }
  }
  if (c.stage !== 'ci' && c.stage !== 'retest' && !c.skipLocal) {
    let s = { ok: true, pr: c.pr }
    if (!c.pr) s = await A(
      `You are in ${REPO} (main checkout). Do exactly this for app "${c.app}", draft folder "${c.folder}" (difficulty ${c.difficulty}). ${clock} ${retry}
1. git fetch origin main && git worktree add ".worktrees/${c.app}" -b "port/${c.app}" origin/main
2. In that worktree: ${c.primary === false ? `copy only the files this target needs from "${c.folder}" into apps/${c.app} (this is a non-primary target of a multi-target draft; do not git mv)` : `git mv "${c.folder}" "apps/${c.app}"`} (the folder name may contain spaces, quote it). Commit "feat(${c.app}): move draft to apps" and git push -u origin port/${c.app}. Change no file content.
3. Write a PR body file outside the repo (/config/.claude/drafts-to-apps-state/${c.app}-body.md) from .github/PULL_REQUEST_TEMPLATE.md keeping all its sections and checkboxes. Check only "New container/image". Leave the test boxes empty. In Notes put "🤖 This PR is AI generated.", the source draft path ${c.folder} and difficulty ${c.difficulty}. End the body with: "🤖 Generated with [Claude Code](https://claude.com/claude-code)".
4. The PR MUST be a DRAFT (nothing in this task asks for ready for review at this point; only a later step marks it ready). gh pr create --draft --base main --head port/${c.app} --title "feat(${c.app}): add ${c.app} image" --body-file <that file>. Then confirm with gh pr view <pr> --json isDraft that it is a draft; if not, run gh pr ready <pr> --undo. Return the PR number.
Do not edit any other file. Never force-push.`,
      { label: `setup:${c.app}`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: SETUP })
    if (!s || !s.ok) { c.status = 'skipped'; c.notes = (s && s.notes) || 'setup failed'; noteFinal(); return }
    const newPr = !c.pr
    if (newPr) { addTime(c, s); c.pr = s.pr }
    if (newPr) {
      // Stage zero: the move commit already carries the first-pass container files, so CI runs on them. Wait, verify, and skip everything else when it is green.
      const z = await waitCI(c)
      if (z.state === 'green') { c.skipLocal = true; c.notes += ' stage 0: CI green and verified on the first-pass files: ' + (z.summary || '') }
      else if (z.state === 'real failure' || z.state === 'unverified') c.stage0 = z.summary || z.state
    }

    if (!c.skipLocal) {
    c.implHaiku = c.difficulty === 'easy'
    const impl = await A(
      `Implement container "${c.app}" in worktree ${c.wt} (branch port/${c.app}, PR #${c.pr}). ${clock}
Bring every file under apps/${c.app}/ (except draft.md) in line with apps/${c.app}/plan.md: Dockerfile, docker-bake.hcl, settings.yaml, container-test.yaml, start.sh, defaults/ etc. Read apps/${c.app}/context/* only when the plan is unclear or wrong, plus a close sibling under apps/ named in the plan. Follow the matching .github/instructions rule files. Do NOT edit plan.md or draft.md. ${nolegal} Where the plan or the first-pass files copy license/legal files, remove those steps. If plan.md contradicts context or a sibling, follow the sources and note it in your result. The image MUST build for both linux/amd64 and linux/arm64: map TARGETARCH to the upstream asset names and use the checksum for each architecture, never hard-code one architecture. Local tests run only on the host's native architecture (arm64), CI builds and tests both. Do not build or run anything. If nothing needs changing, say so and commit nothing. If you are unsure about something in the plan, note it instead of guessing. Otherwise commit "feat(${c.app}): add container files" and git push (never force). ${retry} Notes: list any differences from the plan.${c.stage0 ? ' CI already ran on the first-pass files and reported: ' + c.stage0 : ''}`,
      { label: `implement:${c.app}[${c.difficulty === 'easy' ? 'haiku' : 'sonnet'}]`, phase: 'Run', model: c.difficulty === 'easy' ? 'haiku' : 'sonnet', schema: STEP })
    if (!impl) { await abandon(c, 'unfixable', 'implement agent died', ''); return }
    addTime(c, impl); c.implNotes = impl.notes; c.epoch = (c.epoch || 0) + 1; c.ciOk = false
    }

  }
  if (c.stage === 'retest' && !c.skipLocal) {
    const prep = await A(
      `Prepare container "${c.app}" for a re-test (worktree ${c.wt}, branch port/${c.app}, PR #${c.pr}). ${clock} ${retry}
1. If the PR is closed, reopen it with gh pr reopen ${c.pr}, and if ${c.folder}/result.md exists in the main checkout ${REPO}, git rm -q it there (staged, do not commit). If the worktree ${c.wt} is missing, re-create it from the existing branch: git fetch origin port/${c.app} && git worktree add .worktrees/${c.app} port/${c.app}.
2. Earlier rounds for this branch ran with a non-native (emulated, linux/amd64 on an arm64 host) build, so some fix commits may only work around emulation errors (tar 'Function not implemented'/ENOSYS, extracting with python tarfile, --no-xattrs/--no-acls/--no-same-owner flags added only to dodge such errors, flattening archive paths, extra copy steps). Run git log --oneline origin/main..HEAD, look at each fix commit with git show, and revert (git revert, or edit) only those that exist to dodge emulation errors. Keep fixes that fix real image behaviour. ${nolegal} Commit and git push (never force). Report in notes what you reverted.`,
      { label: `retest-prep:${c.app}`, phase: 'Run', model: 'sonnet', schema: STEP })
    addTime(c, prep); c.epoch = (c.epoch || 0) + 1; c.ciOk = false
    c.rounds = 0; c.fixCount = 0; c.status = 'open'; c.stage = 'build'
  }
  if (c.stage !== 'ci') {
    if (!c.skipLocal && !(await fixRounds(c, null))) return

    // Verified shortcut: finalize right away. Otherwise wait for CI on the pushed head, then finalize.
    if (c.skipLocal) { if (await finalize(c)) return }
    else c.status = 'ci-pending'
  }

  // CI loop for this container
  let reran = false, ciWaits = 0
  while (c.status === 'ci-pending' && !stopAll) {
    if (++ciWaits > 20) { c.notes += ' CI wait limit reached; left ci-pending for the next run'; return }
    const x = await waitCI(c)
    const cvz = { summary: x.summary }
    if (x.state === 'green') {
      c.ciOkSummary = x.summary
      if (!(await finalize(c))) return
    } else if (x.state === 'unverified') {
      // green but the logs do not prove the tests ran and passed: treat as a real failure
      if (!(await fixRounds(c, 'CI green but not verified: ' + (cvz.summary || 'tests not shown to run')))) return
      if (c.skipLocal) { if (!(await finalize(c))) return }
    } else if (x.state === 'infra noise' && !reran) {
      reran = true
      const rr = await A(`Run gh run rerun <run-id> --failed for the failed run of PR #${c.pr} (find it with gh pr checks ${c.pr} / gh run list --branch port/${c.app}). ${clock}`, { label: `rerun:${c.app}`, phase: 'Run', agentType: 'general-purpose', model: 'haiku', schema: STEP })
      addTime(c, rr)
    } else {
      // real failure, or infra noise a second time
      if (!(await fixRounds(c, x.summary || 'CI failure'))) return
      if (c.skipLocal) { if (!(await finalize(c))) return }
    }
  }
}

// ---- Rolling window: WINDOW workers, each takes the next row when its container is final
phase('Run')
const pollerP = poller()
const watcherP = watcher()
async function worker() {
  while (!stopAll) {
    if (started >= MAX_CONTAINERS) return
    if (agents > AGENT_LIMIT - RESERVE) { log('agent budget low: not starting new containers'); return }
    const r = queue.shift()
    if (!r) return
    started++
    const c = mk(r)
    all.push(c); poke2()
    try { await run(c) } catch (e) { c.notes += ' script error: ' + e; if (c.status === 'open') c.status = 'skipped' }
  }
}
await Promise.all(Array.from({ length: WINDOW }, () => worker()))
pollerDone = true; poke(); poke2()
await pollerP
await watcherP

// ---- Report
phase('Report')
await A(`If no container is building any more, remove the old shared builder: run docker buildx rm --force drafts-to-apps (ignore if it does not exist). Never remove any other builder. ${clock}`, { label: 'rm-old-builder', phase: 'Report', agentType: 'general-purpose', model: 'haiku', schema: STEP })
await commitProgress('final')
await progressRunning
const table = all.map(c => ({ app: c.app, difficulty: c.difficulty, pr: c.pr, status: c.status, rounds: c.rounds, activeSeconds: c.active, notes: c.notes }))
log(`agents started: ${agents}; containers started: ${started}; left in queue: ${queue.length}`)
return table
