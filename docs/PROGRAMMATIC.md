Programmatic usage and reporting
================================

Pass the package in `.plugins:` to load it in each worker.

~~~~ arturo
import "unitt"!

report: unitt\run.jobs:2.plugins:["snapshot"] ["specs/html.spec.art"]
print unitt\render.output:"full" 'terminal report
~~~~

Read `report\exitCode` for the run result. Snapshot assertions use the regular
assertion fields `expression`, `passed`, and optional `details`. Mismatch
details have `expected` and `actual` fields. Binary differences use JSON-safe
objects with `type`, `length`, and `value`. Custom reporters receive the same
result tree as Unitt’s built-in reporters.

For direct usage, import `"unitt"!` and `"snapshot"!` in separate statements
before declaring cases.
