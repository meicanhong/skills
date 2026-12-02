# pstack model configuration

Per-role model overrides for pstack skills on Antigravity (`agy`). Each pstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` runs that role on the parent session's model (`invoke_subagent` omits `Model`); an alias entry in a panel list still counts toward that panel's fan-out. `session hook: off` stops the Antigravity pstack `SessionStart` hook from injecting the poteto-mode mandate; any other value, or no line, leaves it on. Setting `PSTACK_SESSION_HOOK=off` in the environment also keeps the hook off when passed to hooks.

feature, refactoring: auto
bug-fix: auto
perf-issue: auto
hillclimb: auto
judgment and prose: auto
strongest judgment: pro
arena runners: auto, flash, flash_lite
arena cross-judge pool: auto, flash, flash_lite
swarm workers: flash
interrogate reviewers: auto, flash, flash_lite
thermos reviewers: auto
no-comments reviewer: flash

session hook: on
