export const meta = {
  name: 'porting-draft-prs',
  description: 'Create a draft PR for every porting/<app> folder that has none, moving it to apps/<app>',
  whenToUse: 'Step 0 of the fix loop in docs/open-pr-ci-status.md. Run before ci-fix-loop, or let ci-fix-loop call it.',
  phases: [
    { title: 'Discover', detail: 'list porting folders without an open PR' },
    { title: 'Create', detail: 'one agent per folder, each in its own worktree' },
    { title: 'Record', detail: 'add the new PRs to the new section of docs/open-pr-ci-status.md' },
  ],
}

// args (all optional): { apps: ["name", ...], limit: 10 }
const opts = args || {}
const DOC = 'docs/open-pr-ci-status.md'

const DISCOVER_SCHEMA = {
  type: 'object',
  properties: {
    missing: { type: 'array', items: { type: 'string' } },
    existing: {
      type: 'array',
      items: {
        type: 'object',
        properties: { app: { type: 'string' }, pr: { type: 'number' } },
        required: ['app', 'pr'],
      },
    },
    skipped: {
      type: 'array',
      items: {
        type: 'object',
        properties: { app: { type: 'string' }, reason: { type: 'string' } },
        required: ['app', 'reason'],
      },
    },
  },
  required: ['missing', 'existing', 'skipped'],
}

const ROW_SCHEMA = {
  type: 'object',
  properties: {
    app: { type: 'string' },
    pr: { type: 'number' },
    url: { type: 'string' },
    sha: { type: 'string' },
    error: { type: 'string' },
  },
  required: ['app'],
}

phase('Discover')
const found = await agent(
  `In /workspaces/containers, list every folder under porting/. For each one, decide whether it already has a PR:
- run \`gh pr list --state open --head porting-add-<app> --json number,title,headRefName,isDraft\` and treat any PR it returns as existing;
- if apps/<app>/ already exists on origin/main, put it in "skipped" with reason "apps/<app> already exists on main".
${opts.apps ? `Only consider these folders: ${JSON.stringify(opts.apps)}.` : ''}
Read only. Change nothing. Return the folders without a PR in "missing".`,
  { label: 'discover porting folders', phase: 'Discover', schema: DISCOVER_SCHEMA, effort: 'low', model: 'haiku' },
)

let todo = found.missing
if (opts.limit && todo.length > opts.limit) {
  log(`${todo.length} folders need a PR; limit ${opts.limit} applies, ${todo.length - opts.limit} left for a later run`)
  todo = todo.slice(0, opts.limit)
}
log(`creating ${todo.length} draft PRs; ${found.existing.length} already have one; ${found.skipped.length} skipped`)

phase('Create')
const CONC = opts.concurrency || 48
const created = new Array(todo.length)
let nextIdx = 0
const createOne = app =>
  agent(
    `Create the draft PR for porting/${app}, following step 0 ("Create missing draft PRs from porting/") of the fix loop in ${DOC}. Read that section first and follow it exactly.

You are in your own git worktree. Start from a fresh origin/main:
  git fetch origin && git switch -c porting-add-${app} origin/main
Then move the folder with \`git mv porting/${app} apps/${app}\`. Read draft.md, plan.md and urls.txt for the PR description, then remove them from apps/${app}. Commit \`feat(${app}): add ${app} image\`, push, and open the PR with \`gh pr create --draft --base main\`. Fill in .github/PULL_REQUEST_TEMPLATE.md, put "🤖 This PR is AI generated." in its Notes section, and leave "Built container locally" unchecked.

Do not fix, build or test the app. Do not edit ${DOC}. If a PR for this app already exists, return its number and do nothing else. On failure, return the error.`,
    { label: `draft PR ${app}`, phase: 'Create', schema: ROW_SCHEMA, isolation: 'worktree', model: 'haiku' },
  ).then(r => r, e => ({ app, error: String(e && e.message || e) }))
await Promise.all(Array.from({ length: Math.min(CONC, todo.length) }, async () => {
  while (nextIdx < todo.length) { const i = nextIdx++; created[i] = await createOne(todo[i]) }
}))

const ok = created.filter(r => r && r.pr && !r.error)
const failed = created.filter(r => !r || r.error)

phase('Record')
if (ok.length) {
  await agent(
    `In /workspaces/containers on branch main, add these PRs as rows in the "## new" table of ${DOC}, following "Keeping this file up to date" in that file:
${JSON.stringify(ok, null, 2)}
Row format: | #<pr> | <app> | Draft PR created from porting/ (head <short sha>, YYYY-MM-DD). No CI result yet. |
Skip a PR that already has a row anywhere in the file. Update the "new" count at the top so it equals the rows in that section.
If the current branch is not main, stop and return an error. Pull first (git pull --ff-only), then commit only ${DOC} with "docs: update open PR CI status" and push to origin main.`,
    { label: 'record new PRs', phase: 'Record', effort: 'low', model: 'haiku' },
  )
}

return { created: ok, failed, existing: found.existing, skipped: found.skipped }
