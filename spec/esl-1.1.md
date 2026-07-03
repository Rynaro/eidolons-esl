# ESL — Eidolons Spec Lifecycle, v1.1

**Status:** stable · **Stamp:** `ESL_VERSION` = `1.1` · **Sibling of:** ECL, EIIS

The key words MUST, MUST NOT, REQUIRED, SHALL, SHOULD, SHOULD NOT, MAY are to be
interpreted as described in RFC 2119 / RFC 8174 (BCP 14).

ESL is a thin **coordination grammar** over the existing Eidolons. It is a
specification plus a standalone bash conformance checker — NOT a runtime, NOT a
roster Eidolon, NOT an install standard. The host LLM remains the runtime; ECL
remains the transport; SPECTRA remains the spec author; CRYSTALIUM remains the
memory.

**Relation to v1.0.** This document is ESL v1.1, additive over
[`spec/esl-1.0.md`](esl-1.0.md) (kept in-tree per `CONTRIBUTING.md` §1 —
minor bumps are a new file, not an edit to the previous one). No field was
removed, no SHOULD was tightened to MUST, and no enum value was removed. Every
clause v1.0 carried under a `(v1.1-additive)` label (the optional EARS
acceptance form, §2.5; the advisory EARS lint C7, §8.2) is now plain normative
v1.1 text — the stamp finally matches the content. Three items are genuinely
new in this document: the memory-preflight gate (§2.6), the fresh-context
verification attestation and its advisory check C8 (§5.4, §8.2), and the ACE
delta rule for living-spec revisions (§6.5). See `CHANGELOG.md` `[1.1.0]` for
the itemized diff.

---

## §1 Scope & anti-scope

1.1 ESL **OWNS** exactly four things: (a) the lifecycle **status vocabulary +
transitions** (§3); (b) the **`change_id` / supersede / diff grammar** (§2, §9);
(c) the mandatory **right-sizing gate** (§4); (d) the **`drift_check` transition
+ spec-of-record rule** (§6).

1.2 ESL **DEFERS** everything else, each named BY VERSION and never re-declared:
artifact schema → **SPECTRA** `spec.{md,yaml}`; transport → **ECL v1.0** envelopes
+ SHA-256 verify gate; persistence → **CRYSTALIUM** bi-temporal `update` +
Semantic/Execution layers; bus → **Junction** `plan_dispatch`. (§5.4 separately
names ECL v2.0's `ise` block and a forward reference beyond it — see that
section; it does not raise ESL's baseline ECL dependency, which is still the
v1.0 envelope + closed performative set.)

1.3 **Anti-scope clause (P0).** A conforming ESL artifact MAY **name** lifecycle
fields and **reference** a deferred schema, performative, or memory layer BY
VERSION. It MUST NOT **re-declare** an artifact schema, a performative, or a
memory layer. Re-declaration is a contract bug. The ONLY ESL-owned schema is the
`status` and `tier` enums in `schema/change.v1.json`. §5.4's C8 attestation
shape is a documented, explicitly-flagged EXCEPTION worth calling out here: it
names a field ESL does not yet see ratified upstream (see §5.4's caveat) —
that is a forward reference under discussion, not a re-declaration of a
shipped schema, and it MUST be reconciled (deleted or aligned) the moment the
referenced ECL revision ships.

1.4 ESL is **opt-in**. A consumer with no ESL awareness remains conformant to
ECL/EIIS unchanged. (Unchanged since v1.0.)

## §2 The change unit

2.1 The unit of work is a **change**, keyed by a `change_id`. Each change is a
per-change folder (OpenSpec-style), described in §9.

2.2 Every change folder MUST contain a `change.json` manifest. Its fields are
defined by `schema/change.v1.json` and are REFERENCED here, not re-declared:
`esl_version`, `change_id`, `status`, `tier`, `maker`, `checker`,
`acceptance_checks[]`, `spec_ref` (REQUIRED); `supersedes`, `superseded_by`,
`created_at`, `drift_checked`, `archive_path`, `has_code`, `memory_preflight`
(OPTIONAL).

2.3 `spec_ref` MUST be a relative path to the SPECTRA-owned `spec.{md,yaml}` or
`null`. It MUST NOT inline the SPECTRA schema.

2.4 `acceptance_checks[]` items carry a GIVEN/WHEN/THEN `id` that points INTO
`spec_ref` plus an OPTIONAL `verify_method` reference. ESL MUST NOT re-define
SPECTRA's GIVEN/WHEN/THEN format.

2.5 **Optional EARS acceptance form.** An `acceptance_checks[]` item MAY be
EITHER a plain string (a free-form criterion or a bare id — the minimal form)
OR a structured object. A structured object MAY adopt the optional **EARS**
form (Easy Approach to Requirements Syntax: `WHEN [event] THE SYSTEM SHALL
[action]`) by carrying `given` / `when` / `then` alongside `id` and
`verify_method`. The EARS fields are advisory polish, NOT a gate: an item is "in
the EARS form" iff it declares at least one of `given` / `when` / `then`, and is
advisory-linted by **C7** (§8.2, SHOULD-level — never blocks). The plain-string
and the minimal `{id, verify_method}` forms stay 100% valid and produce **no**
C7 finding; this clause is additive and backward-compatible. ESL still MUST NOT
re-declare SPECTRA's spec schema — the EARS fields are a thin reference shape on
the change manifest, not an embedded SPECTRA artifact.

2.6 **Memory-preflight gate at `proposed` entry (NEW in v1.1).** A `change.json`
MAY carry a `memory_preflight` object `{ran: bool, records: int ≥ 0}`, recorded
when a change enters `proposed`. It records that the maker queried CRYSTALIUM
(or an equivalent memory MCP) for prior art / related history before authoring
the change — **recall-before-authoring**. `ran` is `true` iff the preflight
query executed, regardless of whether it returned any records; `records` is
the count of relevant records recalled (`0` is a valid, conformant result — an
empty recall is not a failure). `memory_preflight` is OPTIONAL: its absence is
fully conformant — a **graceful-skip** when no memory MCP is available or the
project has not adopted CRYSTALIUM. v1.1 does not gate on its presence or
truthiness: when present it is schema-validated (§8.2 via C1's "valid JSON
against `change.v1.json`'s `additionalProperties:false` discipline"); it is
never enforced by a MUST check. A future ESL revision MAY require it once
adoption data justifies the tightening (`docs/roadmap.md` tracks the
candidate) — implementations SHOULD start recording it now so that future
requirement lands on populated data, not a cold start.

## §3 Lifecycle state machine

3.1 A change moves through five states. Every transition **after `proposed` is
skippable per the right-sizing tier** (§4) — this is a right-sizable machine, not
a mandatory linear gate.

| # | State | Owner | Entering ECL performative | Skippable? |
|---|-------|-------|---------------------------|-----------|
| 0 | `proposed` | SPECTRA emits `spec.{md,yaml}`; Kupo emits a no-spec micro-change for trivial | `PROPOSE` | required entry |
| 1 | `deliberated` | FORGE (only on a real trade-off) | `CRITIQUE` → revised `PROPOSE`; `DECIDE` records routing/approval | **SKIP for lite/trivial** |
| 2 | `in_progress` | Vivi (loop-native maker, isolated worktree) | `DELEGATE` / `ACKNOWLEDGE` | required if ANY code |
| 3 | `verified` | distinct checker (Kupo verifier, or VIGIL on failure) — MUST NOT be the maker | `INFORM(verify_pass)`; `verify_fail` → `ESCALATE` | required to promote |
| 4 | `archived` | IDG moves the folder to `archive/<date>-<change_id>/`; living spec promoted to CRYSTALIUM Semantic | `ACKNOWLEDGE`; `INFORM(promotion)` | required exit |

The optional `memory_preflight` gate (§2.6) also runs at state 0 entry, when
adopted: a maker recalls prior art before SPECTRA (or Kupo, for trivial)
emits the proposal artifact. It is a recording, not a blocking prerequisite —
`proposed` entry does not wait on it.

3.2 The only mandatory spine is `proposed` → (`in_progress` if any code) →
`verified` → `archived`. `deliberated` is conditional on a real trade-off; the
code-states are conditional on there being code. The optional `has_code` boolean
on the manifest is a lifecycle hint declared at `proposed` and read by
`transition`: a no-code change (`has_code` false/absent) MAY skip the code states;
a code change (`has_code` true) MUST pass through `in_progress`. An explicit
per-transition `has_code` input, if supplied, overrides the manifest value
(back-compat). It is a transition input, not a conformance MUST check.

3.3 `status` MUST be one of the five values above. A change MUST NOT enter
`archived` before satisfying §6.4.

## §4 Right-sizing gate

4.1 A **single mandatory, mechanical gate at `proposed` entry** classifies every
change into one of three tiers. Classification MUST NOT be skipped; its output is
usually "less."

4.2 The gate MUST be **mechanical** — a comparison on observable signals, never
an LLM "is this big?" judgment. It consumes three signals: (a) a **files-touched
estimate** (a number from the proposal); (b) the **SPECTRA /12 rubric score**
(already computed by SPECTRA's complexity matrix); (c) a **trade-off-present**
boolean (true iff a competing-approach decision exists — the FORGE trigger).

| Tier | Trigger (ALL must hold for the smaller tier) | Route | Path |
|------|-----------------------------------------------|-------|------|
| `trivial` | files ≤ 2 AND /12 ≤ 4 AND no new behavior contract | Kupo micro-fix, NO spec; `DELEGATE` → Kupo | bypass machine |
| `lite` | bounded scope AND /12 in 5–6 AND single behavior AND no trade-off | SPECTRA one-page spec (GIVEN/WHEN/THEN + acceptance_checks only) | `0→2→3→4` |
| `full` | /12 ≥ 7 OR trade-off present OR system-wide blast radius | full lifecycle | `0→1→2→3→4` |

4.3 **Routing precedence:** any `full` trigger wins; else `trivial` if all
trivial conditions hold; else `lite`. Given the same three signals, the gate MUST
yield the identical tier (determinism).

## §5 Maker/checker rule

5.1 Promotion to `verified` MUST require a `verify_pass` envelope whose author
identity (`from.eidolon`) is **distinct from** the maker identity
(`change.json.maker`). A self-verified change is a contract violation.

5.2 The mechanical lever is identity-inequality on the verify envelope, checkable
by `eidolons run --verify` (reusing `cli/src/verify_envelope.sh`) AND by
`conformance/esl-conformance.sh` (§8). When `status` ∈ {`verified`, `archived`},
the checker MUST block if `maker == checker` or if the verify envelope's
`from.eidolon == change.json.maker`.

5.3 The checker MUST NOT edit the payload. It emits `verify_pass` / `verify_fail`
only; `verify_fail` emits `ESCALATE` and returns the change to `in_progress`.

5.4 **Fresh-context verification attestation (NEW in v1.1, ADVISORY).** §5.1–5.3
mechanize *identity*-separation: checker ≠ maker. v1.1 extends the same
discipline one layer deeper, to **context**-separation, because an identity
check alone does not catch a same-session self-review performed under a
different label. When `status` ∈ {`verified`, `archived`}, the verify envelope
SHOULD carry an `ise.verification` sub-block shaped
`{fresh_context: bool, checker: <slug>, transcript_access: none|artifact-only}`,
with `fresh_context == true`, `transcript_access ∈ {none, artifact-only}`, and
`checker != maker` (the same inequality as §5.1, now read from the attestation
itself rather than only `from.eidolon` — the two MAY diverge, and when they do,
the attestation is the more trustworthy signal). This is checked by
**C8** (§8.2), SHOULD-level in v1.1: it warns, it never blocks. A future ESL
2.0 MAY tighten C8 to a MUST.

> **Caveat (non-normative, load-bearing).** `ise.verification` is a **forward
> reference**: it names a sub-block ESL anticipates in a future ECL minor
> (tentatively "ECL 2.1"), by the same by-version-reference discipline §1.3
> requires — it is NOT a re-declaration, because nothing is being redeclared
> yet. As of this writing, ECL's ratified `ise` object
> (`schemas/envelope.v2.json` `$defs.ise`, ECL v2.0 §6.5) is
> `additionalProperties: false` with only `assertion_grade`, `provenance`, and
> `receiver_authorization` — it does NOT yet include `verification`. An
> envelope populating `ise.verification` today therefore satisfies ESL's C8
> (a permissive jq read, not an ECL-schema-strict validator) but would FAIL
> strict validation against ECL v2.0's own envelope schema. This is deliberate
> forward drift, not a bug: C8 is advisory specifically so early adopters can
> start attesting before the upstream shape is ratified, at the cost of that
> field not yet round-tripping through strict ECL validation. §1.3 requires
> this exception to be reconciled — deleted or realigned to match whatever
> ECL actually ships — the moment a real ECL revision defines `ise.verification`
> or a sibling field for the same purpose.

**Design rationale (one line):** separate-session review measurably
outperforms same-session self-review, and even a context-sharing subagent
review — a maker's own transcript primes the same blind spots into the
reviewer, so context-separation is a distinct, additional signal from
identity-separation alone.

## §6 Living-spec / drift

6.1 Three CRYSTALIUM primitives do three distinct jobs. ESL REFERENCES these
layers by name and MUST NOT re-declare them.

| Job | CRYSTALIUM primitive (referenced) | When |
|---|---|---|
| In-flight spec (mutable) | Execution layer `plan_checkpoint` / `plan_replan` (TTL-bound; a re-scope is a `plan_replan` with `supersedes_id`) | `proposed`..`verified` |
| Durable spec-of-record | Semantic layer promotion (corroborated behavior contract) | verified + archived only |
| Revision of a promoted spec | bi-temporal `update` (invalidate-old via `t_valid_to` + `superseded_by`, write-new; never hard-delete) | a later change alters behavior |

6.2 Only verified + archived specs SHALL be promoted to the Semantic layer.

6.3 A later change that alters a behavior already in the Semantic spec MUST set
`change.json.supersedes` to the prior `change_id`; the revision MUST go through
bi-temporal `update` so the old revision stays auditable.

6.4 **`drift_check` transition.** Before `archived`, the same identity-distinct
checker from §5 MUST re-derive the change's `acceptance_checks` against the
promoted Semantic spec AND the actual tree. A mismatch MUST emit `verify_fail` →
`ESCALATE` (back to `in_progress`). `change.json.drift_checked` MUST be `true`
before a change may enter `archived`.

6.5 **ACE delta rule (NEW in v1.1, advisory).** A revision to a promoted spec
(§6.3's bi-temporal `update`) MUST be expressed as a **structured incremental
amendment** — Add a clause, Change a clause, or supersEde a clause (the "ACE"
discipline) — never as a wholesale regeneration of the document. A revision
names which existing clause(s) it touches and what changes about them, rather
than replacing the document body outright. The `drift_check` transition (§6.4)
SHOULD flag a revision whose diff replaces more than it amends — a mechanical
proxy is a diff that touches a majority of the spec's clauses, or removes
clauses with no corresponding `supersedes` linkage — as a candidate for closer
review before promotion. This is advisory guidance for the `drift_check`
transition, NOT a new mechanical check in `conformance/esl-conformance.sh`: the
conformance checker validates a `change.json` folder on disk; it does not diff
spec-of-record prose across revisions, which is CRYSTALIUM's and the
checker-Eidolon's job at `drift_check` time, not a bash/jq-tractable,
folder-local check. **Rationale:** wholesale regeneration silently discards
prior context and defeats the auditability bi-temporal `update` exists to
provide (§6.1); incremental amendment keeps the spec-of-record diffable and
its provenance traceable — the same anti-erasure principle §5.4 applies to
*review* now applies to *authorship*.

## §7 ECL performative mapping

7.1 ESL rides the **closed ECL v1.0 ten-performative set**. ESL REFERENCES that
set (see `schemas/performative.v1.json` in `Rynaro/eidolons-ecl`) and MUST NOT
enumerate it as ESL-owned.

7.2 Transition-to-performative mapping: entry = `PROPOSE`; deliberation =
`CRITIQUE` → revised `PROPOSE`, with `DECIDE` recording chosen routing/approval;
delegation = `DELEGATE`; acceptance = `ACKNOWLEDGE`; verification =
`INFORM(verify_pass)`, with `verify_fail` → `ESCALATE`; resume = `RESUME`;
refusal = `REFUSE`.

7.3 There is **NO ACCEPT performative** — acceptance is `ACKNOWLEDGE` or a return
`PROPOSE`. Memory ingest at each transition rides the envelope's `context_delta`
FIELD, not a performative.

## §8 Conformance

8.1 `conformance/esl-conformance.sh` is the normative checker: bash 3.2
compatible, deterministic (no LLM, no network), warn/block modes mirroring ECL.
Its input is a change-folder path.

8.2 It runs six **MUST** checks plus two **SHOULD** advisory checks: (1)
`change.json` is valid JSON; (2) `status` and `tier` are legal enum values; (3)
tier-appropriate artifacts are present (`trivial` → no spec required; `lite` →
one-page `spec.md` with non-empty `acceptance_checks`; `full` → `spec.{md,yaml}`);
(4) maker ≠ checker when `status` ∈ {`verified`, `archived`}; (5) `drift_checked
== true` before `archived`; (6) any ECL envelope sidecar is well-formed JSON with
a `performative` in the closed ten-set; **(7, SHOULD) EARS acceptance lint:**
for any `acceptance_checks[]` item in the EARS form (§2.5 — an object declaring
at least one of `given`/`when`/`then`), warn if it is missing or empties any of
`given` / `when` / `then` / `verify_method`; **(8, SHOULD, NEW in v1.1)
fresh-context verification attestation:** when `status` ∈ {`verified`,
`archived`} AND a `verify.envelope.json` sidecar is present in the change
folder, warn if the envelope's `ise.verification` sub-block (§5.4) is absent,
or if `fresh_context != true`, `transcript_access` is not one of {`none`,
`artifact-only`}, or the sub-block's `checker` equals `change.json.maker`. C8
is gated on the verify envelope's *presence*: no `verify.envelope.json` file →
no C8 finding at all (skip, not fail) — there is nothing yet to attest to. C7
and C8 are both **advisory**: neither MUST change the exit code (a C7-only or
C8-only failure → exit 0 even in `--mode block`; only the MUST checks C1–C6
block). C8 emits in the `--json` results array with the same shape as C1–C7
(`{id:"C8", level:"SHOULD", status:"ok|fail", name, reason?}`). **C8 is
advisory at v1.1; a future ESL 2.0 MAY promote it to a MUST check** once
`ise.verification` (or its ratified ECL successor field) has real-world
adoption data (see §5.4's caveat and `docs/roadmap.md`).

8.3 **Exit codes:** `0` conformant (or warnings only in `--mode warn`); `1` usage
error (bad args, missing folder); `3` a hard violation in `--mode block`. `2` is
RESERVED. All human-readable findings go to stderr; `--json` machine summary goes
to stdout only.

> **NOTE (governance, non-normative).** `--mode warn` is the advisory default; a
> project MAY escalate to `--mode block` on a mechanical project-aggregate of the
> §4.2 signals. That escalation is a nexus-side policy recorded in
> `eidolons.mcp.lock`, NOT here — ESL stays opt-in (§1.4). See `docs/escalation.md`.

## §9 Versioning

9.1 ESL versions at the document level (SemVer). The `ESL_VERSION` stamp declares
`MAJOR.MINOR`. A consumer reads it to decide whether ESL grammar is active,
mirroring `ECL_VERSION` / `EIIS_VERSION`.

9.2 A change folder lives under `.spectra/changes/<change_id>/`. It adds a
`changes/` sibling alongside SPECTRA's `plans/` / `state/` / `logs/`; it MUST NOT
introduce a new top-level consumer directory (preserving SPECTRA's
"everything under `.spectra/`" rule). On `archived`, the change folder is
**MOVED** to `.spectra/changes/archive/<date>-<change_id>/` (a move, not a copy:
the active `.spectra/changes/<change_id>/` no longer exists afterward), with
`status` set to `archived` and `archive_path` recording the new location. A
project-scope count of changes (e.g. the `change_count` / `full_ratio`
escalation signals of §4.2) MUST include BOTH active changes
(`.spectra/changes/*`) AND archived ones (`.spectra/changes/archive/*`), so
archiving never drops the escalation signal.

9.3 A version bump of a **referenced** schema (SPECTRA spec profile, ECL
envelope, CRYSTALIUM layer shape) is a `[REVERSAL-CONDITION]`, not a silent
follow: ESL MUST re-version its references deliberately rather than track an
upstream bump implicitly.

9.4 **v1.1 is additive over v1.0.** No field was removed, no SHOULD was
tightened to a MUST, and no enum value was removed or renamed. `spec/esl-1.0.md`
remains in-tree for reference; a `change.json` MAY declare `esl_version: "1.0"`
or `esl_version: "1.1"` — both are conformant, and `conformance/esl-conformance.sh`
does not branch its check logic on the declared `esl_version` (§2.2's field is
descriptive metadata, not a checker-read dispatch key): C7 and C8 evaluate the
artifact's actual shape (does an `acceptance_checks[]` item declare EARS
fields? does a verify envelope carry `ise.verification`?), not its version
stamp, so a `1.0`-stamped manifest that happens to use the EARS form or carry
an attestation gets the same advisory treatment as a `1.1`-stamped one.
