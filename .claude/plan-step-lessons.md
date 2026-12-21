# Plan-step lessons

## Repo rules

- The plans (`ImprovedForever/plans/`, including `execution-log.md` and `outcomes/`) are tracked in the `ImprovedForever` repo and committed on `test/all` only, never on a feature or PR branch; a step is logged once its row is in `execution-log.md`.
- Never check out another branch in the `ImprovedForever` working tree (the game loads it); a run there stays on `test/all`.
- Verify: `luajit tools/loadcheck.lua each` in ImprovedForever (about 5 s, exit 0, no `ERROR` line); `python3 tools/tests_to_lua.py && luajit tools/live_check.lua` in ForeverTestPad.
