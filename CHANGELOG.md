# Changelog

All notable changes to ESL (Eidolons Spec Lifecycle) are documented in this
file. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versioning: [SemVer 2.0](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] — 2026-07-02

### Added

- **`spec/esl-1.1.md` — the v1.1 spec file (the stamp now matches the
  content).** New file per `CONTRIBUTING.md` §1 ("create a new file
  `spec/esl-1.x+1.md` rather than editing the previous one"); `spec/esl-1.0.md`
  stays in-tree for reference. `ESL_VERSION` bumped `1.0` → `1.1`. Every
  clause `esl-1.0.md` carried under a `(v1.1-additive)` label — the optional
  EARS acceptance form (§2.5) and the advisory C7 lint (§8.2) — is now plain
  normative v1.1 text; nothing about their behavior changed, only the stamp
  catching up to what already shipped (see the `has_code` / EARS+C7 /
  escalation entries below — those commits landed against `esl-1.0.md` and are
  carried forward verbatim into `esl-1.1.md`). Three items are genuinely new
  in this release, listed next.
- **New check C8 (SHOULD, advisory) — fresh-context verification attestation
  (`spec/esl-1.1.md` §5.4, §8.2).** Extends C4 from *identity*-inequality
  (maker ≠ checker) to *context*-separation: when `status` ∈ {`verified`,
  `archived`} AND a `verify.envelope.json` sidecar is present, its
  `ise.verification` sub-block (shape `{fresh_context: bool, checker: <slug>,
  transcript_access: none|artifact-only}`) SHOULD be present with
  `fresh_context == true`, `transcript_access ∈ {none, artifact-only}`, and
  `checker != maker`. **C8 is advisory in v1.1 — it NEVER changes the exit
  code** (same discipline as C7; a future ESL 2.0 MAY promote it to a MUST).
  Design rationale: separate-session review measurably outperforms
  same-session self-review and even context-sharing subagent review.
  **Known, deliberate forward drift:** `ise.verification` names a sub-block
  ESL anticipates in a future ECL minor (tentatively "ECL 2.1"); ECL's
  currently-ratified `ise` object (`eidolons-ecl` `schemas/envelope.v2.json`
  `$defs.ise`, ECL v2.0 §6.5) is `additionalProperties:false` and does NOT yet
  include `verification` — an envelope populating it satisfies ESL's C8 (a
  permissive jq read) but would fail strict ECL v2.0 envelope validation.
  `spec/esl-1.1.md` §5.4 documents this caveat inline and §1.3 requires it be
  reconciled the moment a real ECL revision ships the field.
  - `conformance/esl-conformance.sh` — new Check 8 block, gated on
    `verify.envelope.json` being present (no envelope → no C8 record at all,
    not even a skip-marked one); `ESL_CHECKER_VERSION` bumped `1.0.0` →
    `1.1.0` to mark this coordinated release (the `1.0.0` checker had already
    silently grown C7 without a version bump; this release resets that drift).
  - New fixtures: `conformance/tests/fresh-context-attested/` (full
    attestation → C8 `ok`), `conformance/tests/fresh-context-same-session/`
    (the load-bearing advisory proof — manifest-level maker≠checker holds so
    C4 passes, but the attestation reveals `fresh_context:false` and its own
    `checker == maker` → C8 `fail` in `--json`, exit still `0`),
    `conformance/tests/fresh-context-no-envelope/` (status=verified, no
    verify envelope at all → C8 emits no record — the skip case).
- **`memory_preflight` optional manifest field — recall-before-authoring gate
  at `proposed` entry (`spec/esl-1.1.md` §2.6, `schema/change.v1.json`).** A
  `change.json` MAY carry `memory_preflight: {ran: bool, records: int ≥ 0}`,
  recorded when a change enters `proposed`: `ran` records that a CRYSTALIUM
  (or equivalent memory-MCP) preflight query executed; `records` is the
  count recalled (`0` is a valid, conformant result). OPTIONAL and
  graceful-skip: absence is fully conformant (no memory MCP available / not
  yet adopted). Schema-validated when present (`additionalProperties:false`
  object requiring both `ran` and `records`); not gated by any C1–C6 MUST
  check. A future ESL revision may require it once adoption data justifies
  the tightening.
  - New fixtures: `conformance/tests/memory-preflight-recorded/`
    (`{ran:true,records:3}`) and `conformance/tests/memory-preflight-skipped/`
    (`{ran:false,records:0}`) — both schema-valid (spot-checked against
    `schema/change.v1.json` with Python `jsonschema` locally; not a new CI
    dependency — the repo stays jq-only).
- **ACE delta rule for living-spec revisions (`spec/esl-1.1.md` §6.5,
  advisory).** Spec revisions (§6.3's bi-temporal `update`) MUST be expressed
  as structured incremental amendments — **A**dd, **C**hange, or supersEde a
  clause — never a wholesale regeneration of the document. `drift_check`
  (§6.4) SHOULD flag a revision whose diff replaces more than it amends. This
  is a drift-contract clause, not a new mechanical C-check: the conformance
  checker validates an on-disk `change.json` folder, not a diff of
  spec-of-record prose across revisions, so there is no
  `conformance/esl-conformance.sh` change for this item.
- **`.github/workflows/conformance.yml`** — new step running the five v1.1
  fixtures (C8 × 3, `memory_preflight` × 2) through the same block-mode,
  exit-0 proof G2 already runs for the tier examples.
- **PARITY NOTE.** The Go MCP `tonberry` vendors `conformance/esl-conformance.sh`
  with byte-parity CI. This release intentionally creates drift between this
  repo's checker and tonberry's vendored copy until tonberry ships a 0.5
  re-vendor. Do not treat tonberry's byte-parity CI failing after this merge
  as a regression in *this* repo.

### Notes

- v1.1 is additive-only: no field removed, no SHOULD tightened to a MUST, no
  enum value removed (`spec/esl-1.1.md` §9.4). A `change.json` MAY declare
  `esl_version: "1.0"` or `"1.1"`; the checker does not branch on the value.
- `schema/change.v1.json` stays at schema-file version 1 (`change.v1.json`,
  not a new `change.v2.json`) — the new `memory_preflight` property is
  additive-optional, consistent with `CONTRIBUTING.md` §2 ("Adding an
  OPTIONAL field is additive"). Its `$id` was bumped to
  `.../blob/v1.1.0/schema/change.v1.json` to match the tag this ships in.

The following entries were already committed against `spec/esl-1.0.md`
under `[Unreleased]` before this release was cut; they are carried forward
here as part of `[1.1.0]` and are now also reflected as plain (non-additive-
labelled) text in `spec/esl-1.1.md`:

- **`has_code` lifecycle hint (v1.1-additive, backward-compatible).** New OPTIONAL
  boolean `has_code` property on `schema/change.v1.json` (the schema is
  `additionalProperties:false`, so the field MUST be declared to be carried). It is
  a hint declared at `propose` and read by `transition` (ESL §3.2): a no-code change
  may skip the code states, a code change must pass through `in_progress`; an
  explicit per-transition `has_code` input overrides the manifest value. `spec/esl-1.0.md`
  §2.2 lists it among the OPTIONAL fields and §3.2 documents the propose-time
  declaration + transition-read + override semantics. It is a `transition` input,
  NOT a conformance MUST check — the C1–C6 checks and exit-code contract are
  unchanged.
- **§9.2 archive-is-a-MOVE + project-scope counts include archived (clarification).**
  `spec/esl-1.0.md` §9.2 now states that on `archived` the change folder is MOVED
  (not copied) to `.spectra/changes/archive/<date>-<change_id>/` — the active
  `.spectra/changes/<change_id>/` no longer exists afterward — and that a
  project-scope count of changes (the §4.2 `change_count` / `full_ratio`
  escalation signals) MUST include BOTH active (`.spectra/changes/*`) AND archived
  (`.spectra/changes/archive/*`) changes, so archiving never drops the escalation
  signal. Spec/governance clarification only; no conformance-check change.
- **Optional EARS acceptance form + advisory C7 (v1.1-additive, backward-compatible).**
  An `acceptance_checks[]` item MAY now be EITHER a plain string OR a structured
  object; a structured object MAY adopt the **EARS** form (Easy Approach to
  Requirements Syntax: `{id, given, when, then, verify_method}`). New SHOULD-level
  check **C7** in `conformance/esl-conformance.sh` lints EARS-form items (those
  declaring ≥1 of `given`/`when`/`then`) for completeness, warning if any of
  `given`/`when`/`then`/`verify_method` is missing or empty. **C7 is advisory: it
  NEVER changes the exit code** — a C7-only failure stays exit 0 even under
  `--mode block` (only the MUST checks C1–C6 block). Plain-string and minimal
  `{id, verify_method}` items produce **no** C7 finding; all existing
  examples/fixtures stay valid and still exit 0 in block mode.
  - `schema/change.v1.json` — `acceptance_checks[].items` is now
    `oneOf: [string, {object with id + optional given/when/then/verify_method}]`.
    Additive; the plain-string and minimal-object forms remain valid.
  - `spec/esl-1.0.md` — new §2.5 (optional EARS form) and §8.2 check (7) (C7,
    SHOULD-level). Framed as a v1.1-additive, backward-compatible enhancement; the
    opt-in P0 and the exit-code contract are unchanged.
  - Fixtures — `conformance/tests/{ears-complete,ears-missing-field}/` (the
    advisory proof: `ears-missing-field` shows C7 `fail` in `--json` yet exit 0 in
    block mode) and `examples/lite-ears-complete/` (a worked EARS-form change).
- **`docs/escalation.md`** — formalizes the opt-in → forced enforcement policy
  (FORGE Decision 3): `--mode warn` is the advisory default; a project escalates
  to `--mode block` when any project-aggregate of the §4.2 right-sizing signals
  trips a mechanical threshold (`change_count ≥ N`, `repo_loc ≥ L`, or
  `full_ratio ≥ R`; seed defaults N=10 / L=50_000 / R=0.4, tunable knobs). The
  flip is recorded **nexus-side** in `eidolons.mcp.lock`, NOT in `esl-1.0.md`
  (ESL stays opt-in per §1.4); tonberry ships the assessment + the lever while
  the auto-flip *recording* is a deferred nexus follow-up.
- **`spec/esl-1.0.md` §8.3** — a non-normative NOTE pointing to
  `docs/escalation.md`. No change to the opt-in P0, the conformance checks, the
  schema, or the exit-code contract — escalation is governance, not a C-check.

## [1.0.0] — 2026-06-24

### Added

- **`spec/esl-1.0.md`** — the normative Spec Lifecycle contract. Nine sections:
  §1 scope & anti-scope (OWNS/DEFERS by version; the anti-scope MUST-NOT); §2 the
  change unit (`change_id`, fields by reference to `schema/change.v1.json`); §3
  the five-state, tier-skippable lifecycle state machine; §4 the mandatory
  mechanical right-sizing gate (three observable signals → trivial/lite/full);
  §5 the maker ≠ checker rule; §6 living-spec / drift (CRYSTALIUM
  Execution/Semantic/bi-temporal `update` + the `drift_check` transition); §7 the
  ECL closed-10 performative mapping (no ACCEPT; ingest rides `context_delta`);
  §8 conformance (exit codes, warn/block, RFC-2119); §9 versioning.
- **`schema/change.v1.json`** — vendorable JSON Schema (draft 2020-12) for the
  per-change `change.json` manifest. REQUIRED `esl_version`, `change_id`,
  `status`, `tier`, `maker`, `checker`, `acceptance_checks[]`, `spec_ref`;
  OPTIONAL `supersedes`, `superseded_by`, `created_at`, `drift_checked`,
  `archive_path`. The `status` and `tier` enums are the only ESL-owned schema.
- **`conformance/esl-conformance.sh`** — standalone bash 3.2 deterministic
  checker (no LLM, no network). Six mechanical checks (valid JSON; legal
  status/tier enums; tier-appropriate artifacts; maker ≠ checker at
  verified/archived; drift_checked before archive; ECL envelope well-formedness
  + performative-in-closed-10). Modes `--mode warn` (default) / `--mode block`;
  exit codes `0`/`1`/`3`; `--json` machine summary on stdout.
- **`conformance/README.md`** — exit-code table, usage, and the six-check table.
- **`conformance/tests/`** — five violating/control fixtures proving C3/C4/C5 in
  block mode (`maker-equals-checker`, `archive-no-drift`, `full-missing-spec`,
  `lite-missing-spec`, `trivial-no-spec`).
- **`templates/{trivial,lite,full}/`** — per-tier change-folder skeletons. The
  `lite`/`full` spec stubs carry the anti-scope header (SPECTRA owns the spec
  schema; the stub is a slot).
- **`examples/{trivial-typo-fix,lite-add-flag,full-new-subsystem}/`** — one
  worked change per tier, each with `change.json` + ECL `.envelope.json`
  sidecars. The lite/full examples demonstrate maker ≠ checker; the full example
  demonstrates the archive snapshot + Semantic-promotion note.
- **`ESL_VERSION`** — root stamp `1.0` (mirrors `ECL_VERSION` / `EIIS_VERSION`).

### Notes

- ESL is **opt-in** for v1.0; live ECL/EIIS consumers remain conformant
  unchanged.
- The anti-scope clause is P0: ESL names and references SPECTRA/ECL/CRYSTALIUM
  shapes by version and never re-declares them.
- The nexus-awareness PR (the CLAUDE.md ESL block + the EIDOLONS.md cortex
  pointer) is a **separate** follow-on in the nexus repo; no `eidolons spec` CLI
  verb ships in v1.0.

[Unreleased]: https://github.com/Rynaro/eidolons-esl/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/Rynaro/eidolons-esl/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/Rynaro/eidolons-esl/releases/tag/v1.0.0
