# Conformance fixtures

Genuinely-violating change folders that prove the checker blocks each MUST in
`--mode block`, plus positive/advisory controls for the SHOULD-level checks
and the schema-only additive fields. Each violating fixture is a real
violation (proven RED), not a vacuous same-input re-run.

| Fixture | Check | `--mode block` exit | Why |
|---|---|---|---|
| `maker-equals-checker/` | C4 | 3 | status=verified, maker==checker, and verify envelope `from.eidolon`==maker — self-verify is blocked |
| `archive-no-drift/` | C5 | 3 | status=archived with `drift_checked:false` — drift_check must run before archive |
| `full-missing-spec/` | C3 | 3 | tier=full with no `spec.{md,yaml}` present |
| `lite-missing-spec/` | C3 | 3 | tier=lite with no one-page `spec.md` present |
| `trivial-no-spec/` | C3 | 0 | tier=trivial with no spec — NOT a violation (the trivial bypass) |
| `ears-complete/` | C7 | 0 | EARS-complete item (all 4 fields) → C7 `ok`; advisory, exit 0 |
| `ears-missing-field/` | C7 | 0 | EARS item missing `then` → C7 `fail` in `--json`, YET exit 0 in block mode (C7 is SHOULD-level; only C1–C6 block) |
| `fresh-context-attested/` | C8 | 0 | `ise.verification:{fresh_context:true, checker:"kupo-verifier", transcript_access:"artifact-only"}`, distinct from maker `vivi` → C8 `ok` |
| `fresh-context-same-session/` | C8 | 0 | manifest `maker`/`checker` and the envelope's `from.eidolon` all satisfy C4 — but `ise.verification` reveals `fresh_context:false` AND its own `checker` (`vivi`) equals `maker` → C8 `fail` in `--json`, YET exit 0 (SHOULD-level; C8 is a strictly deeper, still-advisory signal than C4) |
| `fresh-context-no-envelope/` | C8 | 0 | status=verified with **no** `verify.envelope.json` file at all → C8 emits **no record** (the gate is "envelope present", not "status requires it") |
| `memory-preflight-recorded/` | schema | 0 | `memory_preflight:{ran:true,records:3}` at `proposed` — schema-valid, no check objects to it |
| `memory-preflight-skipped/` | schema | 0 | `memory_preflight:{ran:false,records:0}` — the graceful-skip shape is equally schema-valid |

`ears-missing-field/` and `fresh-context-same-session/` are the load-bearing
advisory proofs: a genuine C7/C8 `fail` that does NOT escalate the exit code.
The conformant tier examples under `../../examples/` (including the EARS-form
`lite-ears-complete/`) exit 0 in block mode (positive controls).
