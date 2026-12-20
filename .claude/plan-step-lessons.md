# Plan-step lessons

## Repo rules

- The plans (`ImprovedForever/plans/`, including `execution-log.md` and `outcomes/`) are in no repo: `.git/info/exclude` keeps them out on purpose. Edit them on disk and never commit them; a step is logged once its row is in `execution-log.md`.
- Verify: `luajit tools/loadcheck.lua each` in ImprovedForever (about 5 s, exit 0, no `ERROR` line); `python3 tools/tests_to_lua.py && luajit tools/live_check.lua` in ForeverTestPad.
