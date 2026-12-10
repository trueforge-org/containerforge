#!/usr/bin/env python3
"""Print the Workflow `args` for drafts-to-apps-rolling.workflow.js from drafts/worklist.tsv.

Usage: python3 -I docs/drafts-to-apps/make-rows.py [count] [window] [retest=app:pr,app:pr]
Rows whose target already has a merged PR are not filtered here: the script's own
"already done" step skips them. Pass `retest=` for containers that must be re-tested.
"""
import json, sys

count = int(sys.argv[1]) if len(sys.argv) > 1 else 60
window = int(sys.argv[2]) if len(sys.argv) > 2 else 12
retest = {}
for a in sys.argv[3:]:
    if a.startswith("retest="):
        for pair in a[len("retest="):].split(","):
            app, pr = pair.split(":")
            retest[app] = int(pr)

rows = []
with open("drafts/worklist.tsv") as f:
    next(f)
    for line in f:
        c = line.rstrip("\n").split("\t")
        row = {"folder": c[0], "difficulty": c[1], "target": c[2], "primary": c[3] == "yes"}
        if c[2] in retest:
            row.update(stage="retest", pr=retest[c[2]])
        rows.append(row)
rows = ([r for r in rows if r.get("stage") == "retest"] + [r for r in rows if r.get("stage") != "retest"])[:count]
print(json.dumps({"window": window, "rows": rows}))
