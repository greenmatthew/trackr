# Running a manager session on Trackr

The loop is the user-level skill `manager`. This file is what is true of **Trackr**, in the slots
that skill reads, and it repeats nothing from `CLAUDE.md` or skill `task-board`: those are what a
task agent reads, and a copy of them here would drift.

## Queue
- `just next`: the task to dispatch. `just ready` is the whole queue, lowest id first.
- `just waiting`: the asks parked on the user. No agent can clear them; surface them at the end.
- `just board`: validates. Run it after a landing, not before.

## Verify
- Subject `[NNN] <Title>`, or `[board]` for lane moves, with a `Verified:` trailer naming the tier
  the claim rests on: `just test` | `stack` | `emulator` | `phone` | `none - needs phone` (skill
  `task-board`, Finish a task).
- A task that touched `src/Trackr.Mobile*` says `emulator` or higher, and its `## Notes` say what
  the screen showed (`droidctl ui --labels`).
- The agent's quoted `just test` result. Never re-run it.

## Liveness
`[d]otnet (build|test|watch)|[q]emu-system|[d]ocker (build|compose)|[j]ust (test|build)`

## Heartbeat
`3,18,33,48 * * * *`

## Agents
- Opus for every task agent: the setting the user settled in otter on 2026-09-09 and kept since.
  Do not tier by task type without new measurements.
- One emulator, headless (the AVD `trackr-s22`): `droidctl up`. Never `droidctl up --window` or
  `just dev`, which open a window on the user's desktop.

## Handoff
`.claude/state/manager-handoff.md` is the manager's, and `.claude/state/handoff.md` is the
worker's (skill `task-board`, End of a run). Both are gitignored.

## Push
- On. `git push all <sha>:master`: remote `all` is Gitea plus the GitHub mirror. One commit per
  push, oldest first.
- No workflow runs yet (there is no `.gitea/workflows/`), so a push is a backup, not a gate. The
  rule is the same so nothing changes when one arrives.
- Task agents still never push, and `just docs::publish` stays the user's (skill `task-board`,
  Finish a task, step 5).
- Allowed by `.claude/settings.local.json` (`git push *`).
