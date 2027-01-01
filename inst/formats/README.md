# Declarative format schemas and conformance corpus

Machine-checkable materialisation of the mavai family's **declarative
authoring formats** — the contract file and the service-definition file
every family framework reads:

- `mavai-contract/1` — the declarative contract file
  ([schema](schemas/mavai-contract-1.schema.json)).
- `mavai-services/1` — the service-definition file
  ([schema](schemas/mavai-services-1.schema.json)).

This directory is this repository's **second oracle duty**, parallel to and
deliberately separate from the statistical one: `docs/STATISTICAL-COMPANION.md`
paired with `inst/cases/` owns *methodology* truth; the format specifications
paired with these schemas and corpus own *format* truth. Nothing here is
computed in R and nothing here carries statistical authority — mavai-R is the
distribution channel and single-source-of-truth home, hosting these artefacts
because it is already the family's language-neutral, release-tagged channel
with conformance plumbing on the consuming end.

**These artefacts are family engineering infrastructure, not a public
standard.** The canonical prose specifications are maintained in the mavai
family's internal requirements catalog and are not published; the schemas
here are what the implementing frameworks (baseltest, punit, feotest)
conform to — not a specification third-party frameworks are invited to
follow. The schemas validate the parsed YAML document (YAML is the file
encoding; the schema addresses the resulting structure) and carry section
citations into the prose specifications in `$comment` fields; a schema rule
without prose backing is a defect in the schema.

The **conformance corpus** (`corpus/valid/`, `corpus/invalid/`) holds
instance files with expected outcomes — the part schemas alone cannot carry,
because many refusals are semantic (an undeclared view named by `in:`, a
duplicate exploration grid point, per-input expectations under several
criteria, ...). `manifest.yaml` records every corpus entry's expected
outcome (`loads` / `refused: <category>`) and its classification **binding
vs informational**: refusal *categories* bind every consuming framework;
refusal *message texts* are informational (each framework speaks its own
author vocabulary). Each framework carries a vendored, pinned copy of this
corpus and a format-conformance test that diffs the assertions it actually
made against the manifest's binding obligations, so selective assertion
fails the build.

Validation is a build step here too: `scripts/validate_formats.R` (run by
`tests/testthat/test-format-schemas.R` and release CI) refuses to ship a
schema that does not compile, a `valid/` file a schema rejects, or a
corpus file whose manifest classification disagrees with the schema.

Each tagged release bundles this directory as `formats-vX.Y.Z.zip`
alongside `cases-vX.Y.Z.zip`. The *format* version (`mavai-contract/1` →
`/2`) and the *artefact* release version move independently; the manifest
records which format version(s) the corpus covers.

## Input-bound operand conformance

The manifest labels structural acceptance and semantic refusals. For an ordinary input, resolve each complete `from-input` comparison or rubric against that occurrence's `values` before sampling. Preserve the operand's literal type and all existing validation. Only the service input reaches its binding. A valid file containing legacy `expected` issues one diagnostic at its first occurrence per load or compilation. Legacy checks retain their order, scope and optional slack.

The labels in `corpus/bindings/trials.yaml` are binding on execution. Input indices are zero-based. Each judge receives the same service response. The equivalence judge alone receives the reference. Replay the synthetic requests with Python 3, PyYAML and `python3 scripts/check_museum_mock.py /path/to/mavai-mock-lm` in the source checkout. The binary must be version 0.1.0. The replay can only address its own loopback server.

In `corpus/bindings/identity.json`, compare the complete digest. Entries in a match group are interchangeable; different groups require fresh measurement. The preimage is supplied for byte-level diagnostics. Keep the existing corpus identity and judge covariates. Use the assessment covariate only when a bound check consumes data. The four bound-passages examples in the interchange asset use existing standings fields. Input occurrence and criterion/check identity locate a row; expected and observed hold bounded excerpts. Missing or elided data stays missing. A failed trial contributes to the criterion's counts; the longer probabilistic test example passes despite two failed trials.

### Decision-model choice fixtures

Load `corpus/valid/contract-ticket-routing.yaml` with `corpus/valid/decision-router.yaml`. The two provider names and model revisions identify local fixture profiles. The incumbent and candidate use the same four tickets. Each scores 3/4, with different successes on the last two tickets. These counts describe the four observations.

In `corpus/decision-choice/routing.json` each side has the exact System One request body, a synthetic response and the expected canonical answer. The request body for `POST /v1/systemone` contains the ticket, requested model and named question. The gold label belongs to the contract. Response metadata stays outside the scoring document. The answer schema is `schemas/mavai-decision-response-1.schema.json`.

In `normalisation.json`, parse each raw JSON string before collapsing duplicate keys or converting numeric tokens to binary floats. Compare decimal values exactly, allowing an absolute error of 0.000001 only in the total. Each case specifies either the canonical JSON or the reason for invalid delivery. The explicit abstention fixture represents a provider signal at the adapter boundary. The documented System One choice response has no explicit refusal field. A missing answer is an invalid delivery.

From the repository root, run `Rscript scripts/validate_formats.R` with the usual R dependencies and Python 3. The validator replays the checked-in data locally.

The [decision judge profile and cases](corpus/decision-judge/README.md) cover role-specific admission, qualification, exact choices and empirical reuse.
