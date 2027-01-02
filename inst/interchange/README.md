# Interchange schemas and worked examples

Machine-readable schemas and worked examples for the mavai family's
**experiment interchange artefacts** — the framework-neutral YAML documents
the experiment workflows emit, consumed by shared tooling such as the
family's report renderer:

- `mavai-explore-1` — one document per explored experiment configuration
  ([schema](../../schema/mavai-explore-1.schema.json)).
- `mavai-optimize-1` — one document per optimize run: iteration history plus
  convergence ([schema](../../schema/mavai-optimize-1.schema.json)). A
  selecting stepper's optimum rides in `convergence.selection` with its
  pooled evidence (additive, 0.13.0; `optimize-selection.yaml` is the
  `refining-grid` worked example), and `bestIteration` stays the best
  single observation.
- `mavai-baseline-1` — one document per Empirical Baseline: what a measure
  experiment recorded about one service contract's one service, under one
  covariate profile, over one input set
  ([schema](../../schema/mavai-baseline-1.schema.json)). It supersedes the
  three per-framework dialects (`baseltest-baseline-2`, `punit-baseline-3`,
  `feotest-spec-1`). Unlike its siblings a baseline is **read back** — by the
  emitting framework's own resolver, to derive a regression threshold — so it
  carries identity that is compared rather than merely displayed: the tuple
  `(serviceContractId, serviceName, covariateProfile, inputsIdentity)`, no
  element of which keys a record alone.

`naming-explore-stem.yaml` is a derivation case, not a document: given a stem or ordered factors, the expected exploration filename stem, which is also the explore document's `configuration` (catalog EX05, whole-stem bound, amendment 2026-11-04). `scripts/validate_interchange.R` recomputes every expected value with the oracle in `R/explore_stem.R`; emitters assert the `bound` part, and those that derive the stem from factor values assert `stems` too.

The **verdict XML interchange** schemas (`verdict-1.0.xsd` through
`verdict-1.3.xsd`, namespace `http://mavai.org/verdict/1.0`) are published
alongside them in [`schema/`](../../schema/) under the same terms: test
verdicts travel as XML, and the XSD set lets any emitter or consumer validate
a document of any published vintage. The namespace is an identifier, not a
retrieval URL. Frameworks that embed a copy of an XSD at runtime treat it as
a vendored snapshot of the published file, synced per release. From 1.3 the
record carries a first-class `<postcondition-standings>` element (descriptive
per-check tallies with the partial-credit facts stated verbatim); the
`verdict-1.3-typical.xml` example here is validated against the XSD by the
same build step that validates the YAML examples. From 1.7
(Statistical Companion 1.5.0) the record states the methodology version
whose decision rules produced it, the verdict names the versioned rule that
decided (`regression/fisher`, `compliance/exact-binomial`,
`latency/precedence`, `latency/compliance-exact-binomial`, and from 1.10 the two SMOKE rules), a configuration
refused before any sample ran carries every applicable configuration-error
code, as an ordered list, in place of a verdict value, and a service judged
against both a requirement and its baseline carries two criteria over the
same postcondition, each with its own rule and verdict
and the record's verdict is the overall test verdict, composing the
functional criteria with the enforced latency constraints
(`verdict-1.7-typical.xml`, `verdict-1.7-refused.xml`,
`verdict-1.7-two-criteria.xml`, `verdict-1.7-latency-fail.xml`,
`verdict-1.7-latency-saturated.xml`). From 1.8 (Statistical Companion
1.6.0, under which every assertion is enforced by default and a run-time
switch makes the functional dimension, the latency dimension or both
advisory) each dimension states its mode, `enforced` or `advisory`, beside
its verdict (`<composite mode>`, `<latency mode>`); every latency evaluation
is decided by its rule and states that rule's outcome, whatever the mode
(`ADVISORY_WARN` and the evaluation's own mode are withdrawn); and the
record's verdict composes the enforced dimensions only, an advisory one
being reported beside it (`verdict-1.8-typical.xml`,
`verdict-1.8-two-criteria.xml`, `verdict-1.8-refused.xml`,
`verdict-1.8-latency-fail.xml`, `verdict-1.8-latency-saturated.xml`, and one
example per advisory setting: `verdict-1.8-functional-advisory.xml`,
`verdict-1.8-latency-advisory.xml`, `verdict-1.8-both-advisory.xml`).
From 1.9 (the run-controls amendment of `mavai-services/1`, 2026-10-13) a
run stopped by its budget states the exhaustion behaviour applied on
`<termination on-exhausted>` (`INCONCLUSIVE`, `FAIL` or `EVALUATE_PARTIAL`,
the last deciding each criterion by determinacy at the planned sample
count), and `<pacing>` records a declared pacing's keys with only its
effective delay required (`verdict-1.9-budget-inconclusive.xml`,
`verdict-1.9-budget-determinacy-pass.xml`,
`verdict-1.9-budget-determinacy-fail.xml`, `verdict-1.9-budget-fail.xml`).
From 1.10 (Statistical Companion 1.7.0) a normative criterion or an
explicit latency requirement under SMOKE intent is decided by
`compliance/smoke-exact-binomial` or `latency/smoke-compliance-exact-binomial`,
the burden of proof reversed, and states it; `@required-pass` is then the
largest failing count plus one (`verdict-1.10-smoke-pass.xml`,
`verdict-1.10-smoke-fail.xml`).
From 1.11 a criterion row states its mode (Statistical Companion §1.4.5,
§10.2): `inferential` when absent, or `observational` for a zero-failures
criterion, whose row states its counts alone, with no observed rate,
threshold, rule or required count. `<statistics>` describes inferential
criteria only, and a test whose criteria are all observational omits it and
states no sizing approach (`verdict-1.11-zero-failures-pass.xml`,
`verdict-1.11-zero-failures-fail.xml`, and `verdict-1.11-mixed.xml` beside
a compliance criterion).
Earlier XSD versions are unchanged.

From 1.12 a criterion with a judged postcondition names each judge that
decided it: a `<judge>` child with the judge's service name, its
configuration fingerprint, its counts, its undelivered judgements by cause,
the first error messages of failed judge requests and the reasoning of the
trials it failed. A row may state `undecided`, the trials on which a judge
gave no verdict, never counted as failures, and an INCONCLUSIVE row decided
by them states `cause="decided-by-judge-failures"`. For every service 1.12
adds the delivery cause `rate-limited`, the token ledger (`<tokens>` rows in
`<cost>`, whose four attributes keep describing the service under test
only), `<retry>` in `<execution>`, `budget-owner` on `<termination>` and the
termination reason `JUDGE_DEFECT`, whose record carries no verdict value.
The examples: `verdict-1.12-judged-pass.xml`, `-judged-fail.xml`,
`-judged-inconclusive.xml` (undelivered judgements), `-judged-two-models.xml`
(the ledger, and a service measured with retry), `-judged-budget.xml` (a
judge's budget exhausted), `-judge-defect.xml`, and
`-judged-with-judge-contract.xml` (a judged contract beside the judge's own
contract, the two carrying one fingerprint).

The baseline, explore and optimize schemas are extended in place for the
same amendment (`baseline-judged.yaml`, `explore-judged.yaml`,
`optimize-judged.yaml`): `rate-limited` among the delivery causes,
`cost.tokens`, `execution.budgetOwner`, and a judged criterion's `undecided`
count, in the baseline with its breakdown by cause.

**This repository is the publication channel for these artefacts, not their
authority.** The formats are specified canonically in the mavai family's
requirements catalog; the JSON Schemas here are the machine-checkable
structural projection of those specifications, and the YAML files in this
directory are reference documents that conform to them. They ship with this
repository's tagged releases so that every framework's emitter-conformance
test, and every consumer, validates against one pinned, versioned artefact.

Unlike the statistical conformance cases in `inst/cases/`, nothing here is
computed in R and nothing here carries statistical authority: a document
format is not a statistical claim. The statistical values *inside* the
worked examples (observed rates, stated latency percentiles) follow the
family methodology — percentiles are stated value-or-absent under the
emitting framework's minimum-sample gate, which is why several examples
deliberately omit them — but their correctness is established by each
framework's statistics-module conformance suite, not re-verified at the
artefact level.

The schemas check structure only. Semantic obligations — the convergence
block's consistency with the iteration it names, the sortedness of the
latency vector, the gating of stated percentiles — are enforced by each
emitter's conformance tests, as specified in the canonical format
documentation.

Schema evolution is additive-only behind the `schemaVersion` string:
consumers ignore unknown fields, and a breaking change means a new version,
never a mutation of this one.

Verdict 1.13 widens the optional-check allowance to accept fractional percentages. The fractional-slack example preserves the authored spelling `012.50%`.

### Decision-model comparisons

The `decision-comparison/` directory contains two frozen measurements per task, the predeclared manifest, opt-in evidence for each side and the expected descriptive comparison. The schemas for these three JSON documents ship beside the existing baseline schema. Each manifest pins the exact incumbent baseline fingerprint, criterion, full shared identity and permitted provider/model/endpoint triples. Sidecars refer to verified baseline fingerprints. Reports identify the manifest and sidecars by SHA-256 of the file bytes.

In `routing/`, each side has three correct observations out of four. Two are correct for both models and each model has one success the other lacks. The fourth candidate decision is a tie. In `repeated/`, two distinct corpus entries have identical text and different gold labels. Each is measured twice. The candidate abstains once and records a client deadline after two attempts. Its four observations consumed five provider attempts and 236 milliseconds, or 59 milliseconds per attempted occurrence. Usage and cost are available for three occurrences. Its total cost and cost per occurrence are unknown.

The frozen labelled sources are synthetic public fixture data. Real producers keep their private corpus-to-identifier mapping separate from the manifest, sidecars and comparison. The outcome-only profile admits no raw ticket, model response or probabilities. An entirely absent sidecar can yield aggregate counts. A partially recorded sidecar refuses pairing. The JSON case list names edits to the frozen documents and the expected outcomes. Baseline edits in a variant represent newly sealed measurements. Array reversal changes presentation order only. Use `Rscript scripts/validate_interchange.R` in the source checkout to verify the records offline.

The museum-choice records exercise bounded per-check judge evidence in all four modes. Verdict 1.15 includes the 1.14 per-criterion provenance grammar and adds choice evidence. The canonical JSON evidence schema ships alongside the three self-contained YAML schemas.

Verdict 1.16 retains the 1.0 namespace. Each criterion states service-delivery after its judge children. Empty coverage records zero final exhausted service deliveries. Historical rows lack this information. Counts cover final service failures per affected criterion and must not be summed across criteria as distinct invocations. Validate the mixed and observed-zero examples and malformed controls offline with Python 3 and xmllint using `python3 scripts/check_service_delivery.py` in the checkout or extracted archive.

### Paired TEST attachment

A producer may store a JSON attachment identified by `schemaVersion: mavai-paired-test-1` alongside its TEST output. Its `runId` identifies the parent TEST. Existing single-arm XML files and historical readers require no change. A consumer explicitly opening an unknown attachment version should report it as unsupported. The 20 examples under `paired-test/` use the released paired McNemar rule. The optional secondaryCounts object carries descriptive paired cells; only the prespecified primary has inference. An explicit improvement assertion is recorded even when an interrupted or unresolved run withholds its statistical verdict and test outcome. A null ordinary p on a complete record preserves the finite natural log p. Keep sensitive input, response and judge material outside the aggregate attachment.
