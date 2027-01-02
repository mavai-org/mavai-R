# Changelog

All notable changes to the `mavai-R` fixture releases are documented here.
Versions follow the fixture-versioning rules declared in `CLAUDE.md`:
**minor** bumps on 0.x mark breaking changes to fixture content or shape;
**patch** bumps mark additive changes.

## [0.18.1] — unreleased

Adds the optional mavai-paired-test-1 attachment, its 20 examples and offline semantic checker to the interchange archive. Companion 2.0.0 and existing conformance suites retain their published content.

## [0.18.0] — unreleased

**Breaking fixture metadata change.** Companion 2.0.0 introduces the paired sampling model in §3.7. The manifest and every suite now declare methodology version 2.0.0. Update the consumer’s supported methodology and rule inventory when moving its fixture pin. The 19 existing suites retain their inputs, expected results and tolerances. Their content hashes change with the version stamp. Fixture schema version 2 and the mandatory suite roster are unchanged.

The feature-scoped paired_mcnemar suite covers the two-sided exact McNemar decision for one prespecified criterion and projected simultaneous Clopper–Pearson bounds for the paired difference. Its 20 cases include eligibility, incomplete sampling, exact significance boundaries, extreme tails and arm reversal. The package version is 0.18.0.

## [0.17.8] — unreleased

Add verdict XML 1.16 and its offline population checks. Each criterion records the final service delivery failures by cause. An empty service-delivery element states zero. This additive release preserves historical schemas and the existing verdict namespace.

## [0.17.7] — unreleased

Add the separate `mavai-baseline-2` interchange schema and check-to-judge binding corpus alongside v1. The new envelope requires a versioned binding record for empirical reuse, including an explicit empty site list for a proven unjudged measurement. The interchange ZIP carries the executable selection and invariant checks, their fixtures and offline replay instructions. Existing v1 records and statistical fixture suites retain their formats.

## [0.17.6] — unreleased

Additive System One judge profile, bounded choice evidence, qualification inputs and offline identity and scoring cases. Ordinary decision services and language-model judgements retain their existing wire formats.

## [0.17.5] — unreleased

Additive decision-comparison interchange schemas and offline fixtures cover predeclared model swaps, baseline eligibility, repeated occurrences, delivery failures and incomplete cost coverage. The existing baseline format and ordinary matching rules stay compatible.

## [0.17.4] — unreleased

Additive service and canonical response schemas for a single named decision-model choice. The format corpus includes System One request and response fixtures, exact decimal boundary cases and a four-ticket incumbent–candidate comparison.

## [0.17.3] — unreleased

Additive format fixtures label mathematical equality for bound sets, multiset equality for literal and legacy checks, and baseline compatibility for duplicate-sensitive operators in mixed contracts. The nine existing identity digests are unchanged.

## [0.17.2] — unreleased

Additive format fixtures for input-bound criterion operands in mavai-contract/1. The corpus now labels bound and legacy scoring, duplicate input occurrences, rejected bindings, whole-assessment baseline matching and bounded evidence in four saved record formats. The synthetic museum requests can be replayed with mavai-mock-lm 0.1.0.

## [0.17.1] — unreleased

**Corpus only: the judged cases no longer depend on run controls.** No schema, rule, verdict or fixture value changes.

Formats (`formats-v0.17.1.zip`):

- `services-judges.yaml`, which thirteen judged contract cases are loaded with, declared `pacing:` and `budget:` on one judge. A reader that has judged criteria but not yet run controls refused the file, and with it every case that names it, so those cases could only be declared exemptions. The file now declares no run controls.
- New valid case `services-judges-run-controls.yaml`: a judge with `pacing:` and a `budget:` of its own. A reader without run controls exempts this one case, beside `judge-on-exhausted-fail`.
- The mock scenario `mock/judged.yaml` is unchanged: it serves the same models.

## [0.17.0] — 2026-12-06

**Judged criteria, and four additions for every service.** The format amendments of 2026-12-02 let a contract state a property that comparison cannot decide and hand the decision to a judge: a language model declared as a service and used as an instrument. A minor release, by the owner's ruling: each change is an in-place addition and nothing published changes meaning, but together they are a feature release. One behaviour changes for existing users of the frameworks that adopt it: an HTTP 429 becomes a failed sample, where it used to abort the run.

Formats (`formats-v0.17.0.zip`):

- `mavai-contract-1.schema.json`: the postcondition form `judge:` (a criterion's form, a `postconditions:` entry, a per-input `expected:` entry) and its operand `rubric:`, allowed only under an input and only beside `judge:`.
- **A judge may declare its own user message.** `request-template:` on a `language-model-judge`, inline or `{file: <path>}`: the template is sent in place of the default layout, with the placeholders `{{input}}`, `{{response}}` and `{{rubric}}` replaced, verbatim and in one pass. `{{response}}` is required; any other `{{` is refused unless escaped as `\{{`; a template with no `{{rubric}}` makes a judge that takes no rubric; the key is refused beside a stock instruction. The default layout is unchanged for a judge that declares none.
- **A judge under test takes named values.** Each input of a contract whose `service:` is a judge is a judged exchange: an entry with `input:`, `response:` and an optional `rubric:`, each a string. A positional list is refused, as is a judged exchange in a contract whose service is not a judge.
- `mavai-services-1.schema.json`: the built-in type `language-model-judge` (the `language-model` keys minus `response-schema`; `system-prompt` gains the `{stock: judge/<name>@<version>}` form; `on-exhausted: fail` is refused on its budget), and the reader-level key `retry` (`attempts`, `delay-ms`) on both language-model types.
- Corpus, valid: `contract-judge-criterion`, `contract-judge-postconditions`, `contract-judge-per-input-rubric`, `contract-judge-under-test`, `services-judges`, `services-judge-name-mismatch`, `services-retry`, `services-response-schema-without-allowance`, `services-judge-request-template`, `contract-judge-request-template`. Invalid: 32 cases over 25 new categories, 14 structural and 11 semantic.
- New `inst/formats/mock/`: `judged.yaml`, the configuration of the family's mock language-model server for every framework's run-time tests of judged criteria, with a README saying what each model is for. It is written to the format `mavai-mock-lm/1` and names that format version, not a release of the server.
- **The manifest gains an optional `services:` key on a contract entry**: the services file under `valid/` the contract is loaded with. A judged contract resolves its `judge:` names against a services file, so its outcome holds against that file. Entries without the key are loaded as before.
- Every earlier corpus file validates unchanged.

Judgements (new asset `judgements-v0.17.0.zip`, `inst/judgements/`):

- `mavai-judgement-1.schema.json`: a judge's answer, `reasoning` then a `verdict` of `pass`, `fail` or `cannot-judge`.
- `request/fixed-text-1.txt` and `request/golden-requests-1.json`: the judge request's layout, version 1, and eight golden requests stating what binds a reader.
- `request/templated-requests-1.json`: eleven templates with the user message each must produce, byte for byte, and seven templates a reader must refuse. `R/judge_request_template.R` is the oracle (`judge_request_render`, `judge_request_template_refusal`).
- `fingerprints-1.json`: ten conformance cases for a judge's configuration fingerprint (RFC 8785, SHA-256, 12 hexadecimal characters), so that every reader computes one value for one judge. Two are for a judge with a request template: the template's text is a member, and `request-layout` is then absent.
- `stock.yaml` and `stock/`: the stock instructions `judge/equivalent@1` (requires a rubric), `judge/answers-the-question@1` and `judge/refused@1` (take none). **They have not been run against a real model and carry no claim of accuracy**; the README says so.

Interchange (`interchange-v0.17.0.zip`):

- New `schema/verdict-1.12.xsd`, additive over 1.11: on `<criterion>` the optional `undecided` and `cause`, and one `<judge>` child per judge; `<tokens>` rows in `<cost>`; `<retry>` in `<execution>`; `budget-owner` on `<termination>`; the termination reason `JUDGE_DEFECT`. Seven worked examples. Every 1.11 record is a 1.12 record.
- `mavai-baseline-1`, `mavai-explore-1` and `mavai-optimize-1` are extended in place, with no new version: `rate-limited` among the delivery causes; `cost.tokens`; `execution.budgetOwner`; a judged criterion's `undecided` count, in the baseline with `undecidedByCause`. Worked examples `baseline-judged`, `explore-judged`, `optimize-judged`. Every earlier example validates unchanged.
- A test fails the build if the three schemas' delivery-cause lists differ.
- New `schema/mavai-mock-lm-1.schema.json`: the mock server's configuration format. `scripts/validate_formats.R` validates `inst/formats/mock/*.yaml` against it, with no server involved; the server vendors the schema.

Cases (`cases-v0.17.0.zip`):

- New informational suite `judged_criterion_verdict`, 26 cases: the both-ways rule under `compliance/exact-binomial`, `regression/fisher` and the observational rule; a trial's result from its checks in declared order; a judge as a covariate in matching. No decision rule is new and no rule's version changes: the published rules are evaluated on two counts. No other suite changes.
- `R/judged_criterion_verdict.R`: `judged_criterion_verdict`, `judged_trial_result`, `judged_identity_match`.

Documentation:

- `docs/DISTRIBUTIONAL-CONTRACTS.md` 0.9.4: the judge as an instrument, distinguished from a guardrail and held to contracts of its own (§9.1); the caution on labelled exchanges and repetition (§9.2).

## [0.16.3] — 2026-11-15

**Additive: the verdict record states a criterion's mode.** A zero-failures criterion is observational (Statistical Companion §1.4.5): PASS iff no trial failed, with no rate, threshold or decision rule. No verdict schema could say so, so an emitter could present one as an inferential row at threshold 1, the conversion §1.4.5 forbids. The verdict XML specification (amendment 2026-11-15) adds the mode. No case suite changes.

- New `schema/verdict-1.11.xsd`, additive over 1.10: `<criterion>` gains an optional `mode`, `CriterionModeEnum` `inferential` (the default when absent) or `observational`. An observational row carries none of `observed-rate`, `threshold`, `decision-rule`, `decision-rule-version` or `required-pass`. `<statistics>` describes inferential criteria only, and a test whose criteria are all observational omits it and states no sizing approach. These are emitter obligations, stated in the schema's comments, which XSD 1.0 cannot enforce. A 1.10 record whose version reads "1.11" is a 1.11 record when every row it carries is inferential.
- New worked examples, shipped in `interchange-v0.16.3.zip`: `verdict-1.11-zero-failures-pass.xml`, `verdict-1.11-zero-failures-fail.xml`, and `verdict-1.11-mixed.xml` (an observational criterion beside a compliance criterion). Each validates against 1.11 and not against 1.10.
- `tests/testthat/test-interchange-schemas.R`: the examples validate against 1.11 and not 1.10; an observational row states its counts alone; an all-observational record has no `<statistics>` and no sizing approach; an unknown mode is refused.

## [0.16.2] — 2026-11-05

**Additive: a conformance case for exploration filename stems.** Catalog EX05 now bounds the whole stem (amendment 2026-11-04), not only each factor value: a configuration with many factors produced a file name over the common 255-byte limit, and a punit run failed at write time after spending its samples. A stem of at most 200 UTF-8 bytes is unchanged; a longer one becomes the longest prefix of whole characters within 191 bytes, `-`, and the first 8 hex characters of the SHA-256 of the whole stem. The same string is the explore document's `configuration` (mavai-explore-1, amendment 2026-11-04; the schema is unchanged). No case suite changes.

- `inst/interchange/naming-explore-stem.yaml`, shipped in `interchange-v0.16.2.zip`: `bound` (given a stem, the bounded stem: within, at and one byte over the bound, two- and three-byte characters, a late difference) and `stems` (given ordered factors, the expected stem, on inputs where the emitters' per-value steps agree).
- `R/explore_stem.R`: the oracle (`explore_stem`, `explore_stem_bound`, `explore_stem_segment`, `explore_stem_sanitise`), using `digest` (Suggests) for SHA-256.
- `scripts/validate_interchange.R` recomputes every expected stem with the oracle.

## [0.16.1] — 2026-11-03

**Additive: zero-failures criteria in `mavai-contract/1`.** The format amendment of 2026-11-03 lets a criterion declare `zero-failures: true`: an observational criterion, judged PASS iff no trial failed, with no rate, threshold, confidence or decision rule. It is how a categorical clause is stated in a contract file. No case suite changes.

- `inst/formats/schemas/mavai-contract-1.schema.json`: the boolean `zero-failures` key on a criterion; `zero-failures: true` beside `threshold`, `tolerate` or a per-criterion `confidence` is refused.
- Corpus, valid: `contract-zero-failures` (bare), `contract-zero-failures-provenance` (with `threshold-origin`, `contract-ref` and partial credit), `contract-zero-failures-mixed` (beside a normative and an empirical criterion), `contract-zero-failures-false` (`false` means no amendment).
- Corpus, invalid, each its own structural category: `zero-failures-with-threshold`, `zero-failures-with-tolerate`, `zero-failures-with-confidence`, `zero-failures-not-boolean`.

Consumers that have not implemented earlier amendments may adopt this release with a declared exemption list (the format-conformance requirement's declared-exemptions rule, 2026-11-03), never by silent omission.

## [0.16.0] — 2026-10-27

**Breaking: the withdrawn denominator policy leaves the oracle.** Companion 1.3.1 withdrew the per-criterion denominator policy: a criterion's denominator is the full sampling, and a trial that produced no testable value is a FAIL carrying its reason (§1.4.5a). The generators still took a `denominator_policy`, and four informational suites still carried it. No suite in the family-mandatory roster changes, and no other suite changes.

- `criterion_verdict_inferential`, `criterion_verdict_observational`, `baseline_object` and `multi_criteria_scenario_consult_advice`: no `denominator_policy` input or field; `n_c` is `n_attempted`.
- Deleted, because they exist only to show the withdrawn policy or the availability reference the catalog withdrew (CR05, CR06): `regression_policy_diff_conditional`, `regression_policy_diff_marginal`, the observational `*_conditional` cases, `policy_diff_950_evaluable_*`, `consult_advice_cross_policy_counterexample`, `paired_evaluability_content_pattern`, `paired_evaluability_content_non_unit_r_obs` and `cross_policy_structural_mismatch`. With the last one, `structural_error` leaves the scenario suite's binding fields.
- Renamed: the observational `*_marginal` cases lose the suffix. The policy-difference pair is replaced by one case per suite, `regression_no_value_trials_count_as_fail` and `fail_no_value_trials_count_as_fail`: 50 of 1000 trials produced no testable value, and each is a FAIL.
- `two_criteria_inconclusive`, `two_criteria_inconclusive_latency_pass`, `two_criteria_inconclusive_latency_fail` and `two_criteria_fail_dominates_inconclusive` reached INCONCLUSIVE through 20 evaluable trials of 100 under the conditional policy. They are now 20-trial tests; every verdict and count is unchanged.
- Kept: `n_evaluable` and `r_obs`, the companion's evaluability diagnostics (§1.5.2); their values are unchanged.
- `schema/cases.schema.json`: the unused `denominatorPolicy` definition is removed, and a description no longer names the field.
- The observational verdict statements no longer end with "(policy: …)".

*Companion*: Statistical Companion 1.7.1, Document History milestone 20: §8.4.5 no longer lists a denominator-policy mismatch among the hard invalidators. The glossary's Denominator Policy entry records the withdrawal; four other glossary entries no longer name the policy. The methodology version stays 1.7.1.

## [0.15.0] — 2026-10-22

**Breaking: SMOKE decisions enter neither Type-I envelope (Statistical Companion 1.7.1).** Companion 1.7.0 did not say which envelope of §1.4.6 a criterion decided by `compliance/smoke-exact-binomial` or `latency/smoke-compliance-exact-binomial` enters. 1.7.1 states that it enters neither: its alpha bounds a false FAIL of a service that meets its requirement, which is neither envelope's error event, and its PASS claims no compliance. No verdict, count or decision rule changes.

- Methodology version 1.7.1 on every suite and the manifest; this is the breaking change.
- `composite_verdict`: a criterion may name its `decision_rule`; one decided by a SMOKE rule adds nothing to either envelope. Three cases are added: `smoke_only_excluded_from_envelopes`, `smoke_beside_verification_and_regression` and `verification_rule_named_enters_envelope`. Existing cases are unchanged.
- `verdict-1.9.xsd` and `verdict-1.10.xsd`: a comment no longer carries a requirements-catalog code. No definition changes. The 1.10 comment now reads that a 1.10 record's `@methodology-version` is "1.7.0" or later.

*Companion*: Statistical Companion 1.7.1 (§1.4.6, §5.7.3 and the Document History).

## [0.14.0] — 2026-10-22

**Breaking: SMOKE decides a normative criterion by its own rule (Statistical Companion 1.7.0).** Under 1.5.0 and 1.6.0 a normative criterion under SMOKE intent was decided by `compliance/exact-binomial`, so a design too small to demonstrate its requirement could only FAIL, whatever the service did. Under SMOKE the burden of proof is now reversed, at every size: FAIL iff P(K <= k | n, p_req) <= alpha, PASS iff K >= `required_pass`, the largest failing count plus one (0 when no count can FAIL). VERIFICATION is unchanged.

- New decision rules `compliance/smoke-exact-binomial` v1 and `latency/smoke-compliance-exact-binomial` v1 (companion §5.7.3, §12.3.4); methodology version 1.7.0 on every suite and the manifest.
- `compliance_decision`: every case gains the binding `decision_rule` and `required_pass` and the informational `p_value` and `false_non_compliance`. `headline_995_n477_smoke_pass_not_possible` becomes `headline_995_n477_smoke_pass` (now PASS); `p95_n150_smoke_pass_at_k_min` keeps its verdict under the new rule. Thirteen SMOKE cases are added, among them 0.99 over 100 samples (`required_pass` 97), two misses in 30, the five-sample default, a size at which no count can FAIL and an exact boundary on the lower tail.
- `latency_compliance_decision`: every case gains `decision_rule`, `required_within`, `p_value` and `false_non_compliance`. `p95_plan_58_smoke_inconclusive` becomes `p95_plan_58_smoke_pass` (now PASS); five SMOKE cases are added.
- `verdict`: `compliance_smoke_50_of_50_threshold_95` is decided by `compliance/smoke-exact-binomial` and now PASSes; `compliance_smoke_44_of_50_threshold_95` is added (FAIL).
- `feasibility`: the description states what SMOKE now does; no case changes.
- `cases.schema.json`: the decision-rule identifiers gain the two SMOKE rules; fixture schema version 2 is unchanged.

*Verdict interchange*: new `verdict-1.10.xsd`, additive over 1.9: `DecisionRuleEnum` gains the two SMOKE rules, and `@methodology-version` reads "1.7.0". New worked examples `verdict-1.10-smoke-pass.xml` (97 of 97, success guaranteed) and `verdict-1.10-smoke-fail.xml` (the fourth miss at sample 30, failure inevitable).

*Companion*: Statistical Companion 1.7.0 (§5.7.1, §5.7.3, §5.7.4, §10.6, §12.3.4, the decision-rule summary and the Document History); `companion_numbers.R` checks its new worked figures.

## [0.13.1] — 2026-10-18

**Additive: `regression/fisher` cases at low baseline rates with large samples.** Every existing case, the method and the tolerance are unchanged.

There, the cutoff's search probes test counts far above the hypergeometric mode. A lower tail summed downwards from such a count can underflow to 0 when the true p-value is about 1, which pushes the cutoff to the test size. punit 0.15.0 and earlier did this, and the suites had no case that caught it.

- `threshold_derivation` gains four cases at alpha 0.05:

  | Case | Cutoff |
  |---|---|
  | `low_rate_large_n_100_of_10000_test10000_a05` | 78 |
  | `low_rate_large_n_2000_of_10000_test10000_a05` | 1907 |
  | `low_rate_large_n_20000_of_100000_test10000_a05` | 1931 |
  | `low_rate_large_n_100_of_10000_test1000_a05` | 5 |

- `regression_decision` gains three verdicts at 100 of 10000 against a test of 10000:
  - `low_rate_large_n_pass_at_cutoff`;
  - `low_rate_large_n_fail_below_cutoff`;
  - `low_rate_large_n_pass_far_above_mode`. Here 9000 observed PASSes because its p-value is about 1.

## [0.13.0] — 2026-10-18

**Additive: run controls and built-in steppers in `mavai-services/1`, verdict-1.9, and `convergence.selection` in `mavai-optimize-1`.** The run-controls amendment (2026-10-13) lets a service definition declare its pacing and its budget; the numeric-steppers amendment (2026-10-13) makes `linear-sweep` and `refining-grid` family built-in steppers. No fixture in `inst/cases/` changes beyond the case manifest's `fixtureVersion`.

*Formats*: `mavai-services-1.schema.json` gains the reader-level `pacing` key — accepted in every type's `configuration:` and in exploration and optimization overlays, a covariate — with `max-requests-per-second`, `max-requests-per-minute` and `min-ms-per-sample`, at least one; and a sibling `budget:` block, not a covariate, with `time-ms` and `tokens` (one of them required), `token-charge` and `on-exhausted` (`inconclusive`, `fail`, `evaluate-partial`). A bare registration's configuration may hold only reader-level keys. The corpus gains 4 valid cases (`services-run-controls.yaml`, `services-run-controls-bare.yaml` requiring `type:echo`, `services-run-controls-pacing.yaml`, `services-run-controls-budget.yaml`) and 10 structurally refused ones, each with its category in the manifest: `pacing-empty`, `pacing-rate-not-positive`, `pacing-unknown-key`, `budget-limit-missing`, `budget-limit-not-positive`, `budget-on-exhausted-vocabulary`, `budget-unknown-key`, `budget-in-configuration`, `budget-in-exploration`, `budget-in-optimization-initial`.

*Formats, built-in steppers*: an optimization entry naming `linear-sweep` requires a closed `stepper-config` of `key`, a non-zero `step` and `stop`; one naming `refining-grid` requires `key`, `lo`, `hi`, a positive `step` and `min-step`, with optional `confidence` (0 to 1, exclusive), `min-improvement` (at least 0), `confirmation-epochs` (an integer, at least 0) and `prefer` (`low` or `high`), and refuses a `scorer` other than `pass-rate` or `objective: minimize`. A user stepper's `stepper-config` stays open. The corpus gains 1 valid case (`services-steppers-temperature.yaml`), 5 structurally refused ones (`stepper-linear-sweep-zero-step`, `stepper-config-unknown-key`, `stepper-refining-grid-prefer`, `stepper-refining-grid-objective`, `stepper-refining-grid-scorer`) and 2 semantic ones, which the reader refuses (`stepper-refining-grid-bounds`, `stepper-refining-grid-min-step`). The built-in names leave every case's `requires:`, and two existing cases gain a valid `stepper-config` so each is refused for its own category alone.

*Optimize interchange*: `mavai-optimize-1` gains the optional `convergence.selection`, a selecting stepper's optimum with its pooled successes and trials, rate, two-sided interval and confidence, stopping reason, whether it was confirmed, and its finalists' standings; `bestIteration` is re-described as the best single observation. Additive: every earlier artefact validates. One worked example (`optimize-selection.yaml`, a `refining-grid` run).

*Verdict interchange*: new `verdict-1.9.xsd`, additive over 1.8 (a 1.8 record relabelled 1.9 validates). `<termination>` gains `@on-exhausted` — `INCONCLUSIVE`, `FAIL` or `EVALUATE_PARTIAL` — present exactly when the reason is `TIME_BUDGET_EXHAUSTED` or `TOKEN_BUDGET_EXHAUSTED`; under `EVALUATE_PARTIAL` a criterion is decided only by determinacy at the planned sample count (PASS once its passes reach `@required-pass`, FAIL once they plus the samples not run cannot, INCONCLUSIVE otherwise), never at the truncated count. `<pacing>`'s declared values and concurrency attributes become optional, `@min-ms-per-sample` is added, and `@effective-min-delay-ms` stays required. Four worked examples, one per behaviour and outcome; tests pin the rules XSD 1.0 cannot state.

## [0.12.0] — 2026-10-06

**Breaking: the fixtures implement Statistical Companion 1.6.0, under which every assertion is enforced by default.** Functional criteria and latency constraints, normative and empirical, count towards the test verdict by default; a run-time switch makes the functional dimension, the latency dimension or both advisory. An advisory dimension is decided by its proper rule and reported, but never enters the test verdict and never fails the test. No decision rule, cutoff, rank or worked number changes; which verdicts bind does, so a test verdict can. Every fixture file and the manifest now state methodology 1.6.0.

- `verdict`: the `test_verdict` cases gain the input `advisory` (the switch setting: `[]`, `["functional"]`, `["latency"]` or both) and the binding expected fields `functional_mode` and `latency_mode` (`enforced` or `advisory`, null for a dimension the test does not carry). `latency_verdict` is the composite of every latency constraint, each decided by its rule; `test_verdict` composes the enforced dimensions only, and is PASS when none is enforced; `triggering` names criteria and constraints of the enforced dimensions only. A latency constraint loses its `mode` input and its `participates` output; `ADVISORY_PASS` and `ADVISORY_WARN` are gone. New cases, one per switch setting on a test in which both dimensions fail (`test_switch_none_both_fail`, `test_switch_functional_both_fail`, `test_switch_latency_both_fail`, `test_switch_both_both_fail`), plus `test_switch_latency_fail_does_not_fail_test` and `test_switch_functional_latency_saturated`; `test_advisory_breach_does_not_change_verdict` is withdrawn.
- `latency_percentile_minimums`: the `nondegeneracy_decision` cases lose the input `enforced`; the gate applies to a baseline-derived assertion only, and below the minimum it is INCONCLUSIVE under VERIFICATION, enforced or advisory, and INDICATIVE under SMOKE. `p95_actual19_verification_advisory_indicative` becomes `p95_actual19_verification_inconclusive` (INDICATIVE becomes INCONCLUSIVE); `explicit_p50_actual4_advisory_indicative` is withdrawn; the cases named `*_enforced_*` drop the word.
- `latency_compliance_decision`: the informational `advisory_percentile_pass` is renamed `raw_percentile_pass`, and the cases `p95_n100_advisory_pass_not_demonstrated` and `p95_n100_advisory_fail` become `p95_n100_raw_pass_not_demonstrated` and `p95_n100_raw_fail`: the raw comparison is a labelled figure (for SMOKE runs), not an advisory verdict.
- `multi_criteria_scenario_consult_advice`: the latency constraints lose `mode` and `participates`; no verdict changes.

*Verdict interchange*: new `verdict-1.8.xsd`, a clean break from 1.7 (which is unchanged). `<per-criterion>/<composite>` gains the required `mode` and `<latency>` the `mode` (present exactly when its `verdict` is): `enforced` or `advisory`, the functional and latency dimensions' modes; `EnforcementModeEnum` becomes `enforced | advisory` (was `strict | advisory`). `<latency>/@verdict` composes every evaluation, whatever the mode; `strict-violations` and `advisory-violations` are withdrawn. A latency evaluation loses `mode`, must state `decision-rule` and `decision-rule-version`, and its `status` is its rule's outcome: `PASS`, `FAIL` (was `STRICT_FAIL`), `INFEASIBLE` or `SATURATED`; `ADVISORY_WARN` is withdrawn. `<verdict>/@value` composes the enforced dimensions only, PASS when none is. Worked examples: `verdict-1.8-typical.xml`, `-two-criteria`, `-refused`, `-latency-fail`, `-latency-saturated`, and one per advisory setting, `-functional-advisory`, `-latency-advisory`, `-both-advisory`; new tests check that each example's verdict is `test_verdict()` over its enforced dimensions.

## [0.11.2] — 2026-09-30

**Additive: a criterion row states the count it needed.** In `verdict-1.7.xsd` a criterion row gains the optional `required-pass`: the smallest passing count under the rule that decided it - the Fisher cutoff c for `regression/fisher`, k_min for `compliance/exact-binomial` - so PASS iff `pass >= required-pass`. The row's `threshold` is c / n for regression but the requirement p_req for compliance, which is not the bar; a presentational reader could not show the bar without computing it. Absent when no rule decided the criterion or no count can pass. The worked examples carry it (91 on the regression rows, 97 on the compliance row of `verdict-1.7-two-criteria.xml`, 17 in `verdict-1.7-latency-saturated.xml`); the interchange tests check it against the verdict and, for regression, against the oracle's Fisher cutoff. No fixture, rule or number changes; methodology stays 1.5.0.

## [0.11.1] — 2026-09-28

**Additive: a saturated latency evaluation can be recorded.** In `verdict-1.7.xsd` a latency evaluation gains the status `SATURATED` - a baseline-derived constraint for which no baseline rank keeps the no-degradation breach probability at or below alpha (Statistical Companion §12.4.2) - and `threshold-ms` becomes optional, absent exactly for that status. XSD 1.0 cannot state the co-constraint, so the interchange tests enforce it over the worked examples. New worked example `verdict-1.7-latency-saturated.xml`: functional PASS, a saturated p95 constraint, the latency and test verdicts INCONCLUSIVE. No fixture, rule or number changes; methodology stays 1.5.0.

## [0.11.0] — 2026-09-27

**Breaking: the fixtures implement Statistical Companion 1.5.0.** The three verdict-producing procedures change, so cutoffs, ranks, sample sizes, feasibility and verdicts change against methodology 1.4.1. Every fixture file and the manifest now say which methodology they implement. The 1.4.1 fixtures remain reproducible from the `v0.10.13` release assets, which are not changed.

*New decision rules*, each with a versioned identifier carried by the fixtures that depend on it:

- `regression/fisher` v1 — empirical regression. The integer cutoff c is the smallest test count whose one-sided Fisher p-value — the hypergeometric lower tail P(X <= k_t) with s = K_b + k_t pooled successes over n_b + n_t trials — exceeds alpha; PASS iff K_t >= c. It weighs baseline and test evidence jointly and replaces the Wilson lower bound of the baseline rate evaluated at the test size, and the perfect-baseline substitution with it: the cutoff is monotone in the baseline count (99/100 gives 94, 100/100 gives 96, where 1.4.1 gave 96 then 94). Its exact unconditional false-degradation probability, with both counts random, never exceeds alpha, at any baseline size and any alpha, so no empirical configuration is refused on calibration grounds.
- `compliance/exact-binomial` v1 — normative compliance. k_min = min{k : P_{p_req}(K >= k) <= alpha}; PASS iff K >= k_min. It replaces the Wilson clearance. Feasibility becomes n >= ceiling(log(alpha) / log(p_req)) (598 for 99.5% at alpha 0.05, 2995 for 99.9%), and sizing becomes the exact smallest n from which power stays at target (694 for p_req 0.95, delta 0.02, alpha 0.05), with the midway alternative (p_req + 1)/2 where p_req + delta >= 1, or a declared alternative rate in (p_req, 1] in place of either; the alternative's kind (MARGIN, MIDWAY or DECLARED) is reported.
- `latency/precedence` v1 — latency regression. The threshold rank is the smallest baseline rank whose exact, distribution-free no-degradation breach probability for the test's nearest-rank percentile is at most alpha; INCONCLUSIVE with `saturated: true` when none is. It replaces the order-statistic confidence bound on the baseline quantile, whose breach probability for a future test reached 46%. The fixture inputs gain `test_samples`.

- `latency/compliance-exact-binomial` v1 — explicit latency requirements. A requirement that the p-th percentile of successful latencies is at most tau is tested as H0: F(tau) <= p: the count Y of successful latencies at or below tau is judged by `compliance/exact-binomial` unchanged, with p_req = p over the realised number of successful latencies; PASS iff Y >= y_min, INCONCLUSIVE when too few successful latencies arrived for any count to pass. Under VERIFICATION a plan whose planned samples are below the feasibility minimum is refused as `COMPLIANCE_INFEASIBLE`. The raw comparison of the observed percentile with tau, which at the boundary passes about 62% of the time (p95, 100 latencies), is reported as an advisory figure and decides nothing.

*The overall test verdict*: a test's verdict composes its functional dimension (V_rate, the structural composite of its criteria) and its latency dimension (V_latency, the same composite over its enforced latency constraints; advisory constraints never participate) by the structural rule — PASS if both pass, FAIL if either fails, INCONCLUSIVE otherwise; a test without functional criteria has V_test = V_latency, one without enforced latency constraints V_test = V_rate. New functions `test_verdict()` and `latency_constraint_verdict()`. The `verdict` suite gains five `test_verdict` cases (functional PASS with latency FAIL, functional PASS with latency INCONCLUSIVE, functional FAIL with latency PASS, a latency-only test, an advisory breach that changes nothing); `multi_criteria_scenario_consult_advice` states `latency_verdict`, `test_verdict` and `test_triggering` on every case and gains two cases with an enforced latency constraint (functional INCONCLUSIVE with latency PASS, and with latency FAIL). `verdict-1.7.xsd` documents the record's verdict as V_test and gains the optional `verdict` attribute on `<latency>` (V_latency); `<verdict>` states a rule only when one rule decided the whole test; new worked example `verdict-1.7-latency-fail.xml`.

The 1.4.1 rules survive in the R package only, as `regression/wilson-reference`, `latency/order-statistic-bound` and `compliance/wilson-clearance`, for reproducing 1.4.1 outputs; no fixture is computed from them.

*New configuration errors*, refused before any sample runs and published as binding `configuration_error` fields: `TEST_LARGER_THAN_BASELINE` (a test whose planned sample size exceeds its baseline run's, judged once on the sampling for every criterion the test carries, pass-rate and latency alike — mavai's design policy, not a statistical necessity) and `COMPLIANCE_INFEASIBLE` (a normative design too small to PASS, under VERIFICATION intent; SMOKE runs and reports `pass_possible: false`). `configuration_error` is a list of every applicable code in the fixed order `TEST_LARGER_THAN_BASELINE`, `COMPLIANCE_INFEASIBLE` — empty when the configuration is valid — so a configuration with two invalid parts reports both. A service judged against both a requirement and its baseline carries two criteria over the same postconditions and observations — a compliance criterion and a regression criterion, each with one rule, one alpha, one threshold origin and one verdict — composed by the ordinary structural composite; a test carrying both is refused whole when any part is invalid. The `verdict` suite's `two_criteria_*` cases (inputs `compliance_criterion`, `compliance_alpha`, `regression_criterion`, `regression_alpha`; outputs `criteria`, `triggering_criteria` and the two envelopes) cover the three refusals, one with both codes, and the four decided outcomes; `multi_criteria_scenario_consult_advice` gains five `two_criteria_*` scenarios, one INCONCLUSIVE.

*Suites*:

- New: `compliance_decision` (the exact-binomial verdict, with the VERIFICATION refusal and the SMOKE "PASS not possible" outcome); `latency_compliance_decision` (explicit latency requirements under `latency/compliance-exact-binomial`: inputs percentile, `threshold_ms`, alpha, intent, `planned_samples` and the successful `latencies`; binding `test_samples`, `within_threshold`, `y_min`, `pass_possible`, `verdict`, `configuration_error`; informational `false_compliance`, `clopper_pearson_lower`, `observed_percentile_ms`, `advisory_percentile_pass`; published and optional).
- Re-based: `threshold_derivation` and `regression_decision` on `regression/fisher` (the compliance cases of `regression_decision` move to `compliance_decision`; the conflation-detector pair now spans the two suites), with the threshold-first cases of `threshold_derivation` now the implied alpha of a declared cutoff (`declared_cutoff` in, `implied_alpha` and `is_sound` out); `risk_driven_sizing` on the exact power of `regression/fisher` at a declared design alternative rate (inputs gain `baseline_trials` and take `alpha`; `minimum_acceptable_rate` becomes `design_alternative_rate` — the true rate at which the test must reach its target power, not a tolerance: the test still flags any degradation from the baseline; required n is the smallest n_t <= n_b from which power stays at target; `floor` is withdrawn; refusals ZERO_BASELINE, ALTERNATIVE_NOT_BELOW_BASELINE (formerly EMPTY_TOLERANCE_INTERVAL), TEST_LARGER_THAN_BASELINE and BASELINE_TOO_SMALL; cases `wide_tolerance_is_cheap`, `baseline_too_small_for_tolerance` and `tolerance_at_baseline_refused` are renamed `large_design_drop_is_cheap`, `baseline_too_small_for_design` and `design_alternative_at_baseline_refused`; the suite now names two sizing operations: design sizing before a baseline exists (the existing approaches, design power, baseline and test planned together) and resolved sizing against an existing baseline — new approaches `resolved_required_n` (inputs `baseline_successes`, `baseline_trials`, `design_alternative_rate`, `alpha`, `target_power`; outputs `required_n`, `resolved_power`, `first_crossing`) and `resolved_power_at` (outputs `cutoff_integer`, `resolved_power`) — where BASELINE_TOO_SMALL is judged by resolved power: 951 of 1000 at a design rate of 0.925 is admitted from 966 (design sizing for the same planned baseline is refused, case `design_section_10_3_planned_1000_at_0951_vs_0925`)); `latency_threshold` on `latency/precedence` (inputs gain the two runs' sampling sizes `baseline_samples` and `planned_samples`, and expected outputs the binding `configuration_error`; new cases `refused_planned_test_larger_than_baseline`, where `test_samples` is null because nothing runs, and `latency_counts_not_compared_p50`, where the test has more successful latencies than the baseline and is admitted); `latency_percentile_minimums` keeps its emission minimums and replaces the Wilks bound-existence minimums (the existence condition of the withdrawn confidence bound) by `precedence_existence` cases — inputs baseline size, test size, percentile and alpha; outputs `saturated` and `rank` — the existence condition of `latency/precedence`, binding on the actual number of successful latencies after the run — and adds `precedence_planning` cases, the pre-run check on the expected successful count floor(planned × baseline success rate), which is an expectation and not a lower bound: inputs `baseline_trials`, `planned_samples`, `baseline_success_rate`, percentile and alpha; outputs `expected_test_samples`, `warning`, `planning_rank` and `minimum_baseline_trials`, a warning and planning figures, never a verdict; and the §12.5.3 non-degeneracy check likewise: `nondegeneracy_planning` cases (inputs percentile, `planned_samples`, `baseline_success_rate`; outputs `expected_test_samples`, `minimum_contributing_samples`, `warning`, `planned_samples_needed`) warn before the run instead of refusing, and `nondegeneracy_decision` cases (inputs percentile, the actual `test_samples`, intent, `enforced`, `threshold_source`; outputs `applies`, `degenerate` and `outcome`: DECIDED, INCONCLUSIVE for an enforced baseline-derived VERIFICATION assertion below the minimum, INDICATIVE otherwise) decide after it. The gate applies where the decision statistic is the empirical percentile — a baseline-derived assertion or an advisory raw comparison — and not to an enforced explicit requirement, which has only its exact-binomial feasibility condition (`applies: false`; new `latency_compliance_decision` case `explicit_p50_n4_alpha010_pass`: p50, alpha 0.10, 4 latencies, y_min 4). The p50 minimum stays 5, an engineering minimum beside the mathematical minimum of 3; `feasibility` on the exact test (inputs take `alpha`; `criterion` is `exact_binomial_pass_possible`); `power_analysis` on exact power and sizing (compliance sizing, with cases at a declared alternative rate (`alternative_rate` input, `alternative_kind` DECLARED); the design power of the regression rule at a declared margin (`design_power`, baseline and test both yet to be drawn); the new `regression_resolved_power` approach, the power of the test resolved against an observed baseline, whose cutoff is fixed, at a design alternative rate (`resolved_test_power`), reported beside the design power and named apart; and the minimum detectable degradation at 80% power); `verdict` on the two ruled rules, each case naming its rule — the point-estimate rule (PASS iff p_hat >= threshold) and its Wald z statistic, p-value and false-positive probability are withdrawn; `criterion_verdict_inferential` and `multi_criteria_scenario_consult_advice` on the new rules (informational; a regression criterion's observed-rate strand restates its verdict, since K_c >= c iff p_hat_c >= c/n_c, so its operational caution is never STRANDS_DISAGREE).
- One run, one sampling: every criterion of a run shares its sampling, and differing input populations are separate contracts and tests. `multi_criteria_scenario_consult_advice` replaces its single three-criterion consult-advice run (1000, 200 and 800 trials in one run) by three tests, one sampling each — `consult_advice_well_formed` (consult-advice@5 over V_prod), `consult_advice_readability` (consult-advice-readability@1 over V_complexity) and `consult_advice_self_harm_probe` (consult-advice-self-harm-probe@1 over V_probe), the one canonical consult-advice example — with `consult_advice_readability_passing_counterfactual` and the cross-policy case on the readability test; `consult_advice_locked_section_10_3` and `consult_advice_passing_counterfactual` are dropped. `baseline_object` splits `consult_advice_eu_weekday` into three one-sampling baselines (adding `consult_advice_readability_eu_weekday` and `consult_advice_self_harm_probe_eu_weekday`), reduces the divergent-profile and cross-policy counterexamples to the one contract each exercises, and corrects the perfect-baseline description to the Fisher rule.
- Inputs of the decision suites take `alpha` instead of `confidence`.
- Every case whose empirical test was larger than its baseline is replaced by a refusal case, and each decision suite gains the boundary n_t = n_b.
- Dropped: `latency_threshold_bootstrap` (a comparison of the withdrawn order-statistic bound), and every case name listed in the 0.10.13 manifest for the re-based suites (they are renamed with their new inputs).
- Cases unchanged (the files gain only the version fields): `wilson_ci`, `wilson_lower` (descriptive primitives, no longer deciding anything), `latency_percentile`, `criterion_verdict_observational`, `composite_verdict`.
- Family-mandatory roster: `wilson_ci`, `wilson_lower`, `regression_decision`, `compliance_decision`, `latency_threshold`, `feasibility`, `power_analysis`, `verdict`.

*Binding classification*: `size_at_assumed_common_rate` (formerly `achieved_size`: the unconditional size of the procedure were the unknown common rate the baseline's observed rate, not a property of the run), `threshold_real` (now c/n_t) and `displayed_rate` are informational report values; the binding fields are the decision artefacts — cutoff, k_min, rank, saturated, verdict, configuration error. Also informational: `false_compliance`, `clopper_pearson_lower`, the latency `breach_probability`, `test_rank`, `n` and `baseline_percentile`, the verdict suite's `observed_rate`, and sizing's `first_crossing`.

*Schema changes*: fixture schema version 2. `cases.schema.json` requires `methodologyVersion`, `fixtureSchemaVersion` and `decisionRules` (a list of `{id, version}`) on every suite and admits a per-case `decisionRule`; the manifest (`manifestVersion` 2) carries the same versions, the decision-rule registry, the configuration-error codes and each suite's rules. `schema/verdict-1.7.xsd` adds `methodology-version` (required) to the record, `decision-rule` and `decision-rule-version` to the verdict and to criterion rows, `configuration-error` to the verdict (a space-separated list of every applicable code in the fixed order; a refused record states the codes and no value), the informational `size-at-assumed-common-rate`, `design-alternative-rate`, `design-power` and `resolved-test-power` to the statistics element, `decision-rule`, `decision-rule-version`, `within-threshold` and `required-within` to latency evaluations (a strict explicit evaluation is decided by `latency/compliance-exact-binomial`; an advisory one by no rule), and the termination reason `CONFIGURATION_REFUSED`; worked examples `verdict-1.7-typical.xml`, `verdict-1.7-refused.xml` (a configuration refused with both codes) and `verdict-1.7-two-criteria.xml` (a compliance criterion that fails and a regression criterion that passes over the same samples). Earlier XSD versions and the baseline interchange's `procedure: REGRESSION | COMPLIANCE` field are unchanged.

*Generation and certification*: `scripts/generate_all.R` is the one generator (the stale exported `generate_all()` is removed); a new workflow regenerates the fixtures, fails on any difference from the committed files, runs the testthat suite and validates the schemas. `scripts/certify.R` produces the calibration and power surfaces of the three rules over the operating envelope and beyond the certified baseline range — regression size (at or below alpha everywhere scanned) and power, with the beta-binomial predictive rule's power beside it as a disclosure of the Fisher rule's conservatism, latency breach, compliance false compliance and exact sizing — and the release workflow attaches them as a separate `certification-vX.Y.Z.zip`, never inside the cases bundle.

*Exact boundaries*: every exact rule applies one documented convention — compute in double precision; when a probability lies within a relative 1e-9 of alpha, recompute it exactly in rational arithmetic (the `gmp` package, now imported) from the declared inputs, read as exact decimals; apply the inclusive rule. It moves the latency existence minimums at the top rank (a baseline of 950 now supports a p99 test of 50; 190 a p95 or p99 test of 10; 475 a p99 test of 25). New exact-boundary cases in `threshold_derivation`, `regression_decision`, `compliance_decision`, `feasibility` and `latency_percentile_minimums`, named `exact_boundary`, fail an implementation that compares doubles alone.

*Statistical Companion*: `docs/STATISTICAL-COMPANION.md` is rewritten for methodology 1.5.0. `scripts/companion_numbers.R` computes every worked number the companion quotes from the package's own functions and fails if the text disagrees; the conformance workflow and the test suite run it.

## [0.10.13] — 2026-08-19

**The zero baseline becomes assertable, and a decision-rule defect it exposed is fixed.** Additive: nine new cases, one new expected field, no existing expected value changed.

`wilson_lower_from_rate` did not reliably return zero at a zero rate. The formula's leading term and its radical are the same quantity there, `z²/(2n)`, so the bound is exactly 0 — but binary floating point does not always cancel them, leaving a residue near 1e-18 at 265 of the first 1000 sample sizes at one-sided 90%, 201 at 95%, and 121 at 99%. The residue is invisible against any tolerance a suite would set and decisive on the artefact that binds: `ceiling(n_test × threshold)` turns it into a cutoff of 1, so roughly one test size in five demanded a success of a test that the evidence says can demand nothing. Fixed by returning the algebraic value at `p̂ = 0`. **No published expectation moves** — the residue had never reached a fixture, because no fixture had ever put a zero baseline through a threshold.

New cases, all at boundaries no suite previously exercised:

- `threshold_derivation` (+3, family-mandatory) — a zero baseline at three test sizes and two confidence levels. Threshold 0, cutoff 0, achieved size 0.
- `regression_decision` (+2, family-mandatory) — the same degeneration composed into a verdict: cutoff 0, so a test that observed nothing PASSES. Correct, and the shape a framework is likeliest to get wrong.
- `risk_driven_sizing` (+4) — the §5.4.1 domain restriction, previously expressed by *declining to emit cases* outside it. Now published as refusals: `sizing_gate` REFUSE, every numeric expectation null, `refusal_category` naming the cause (`ZERO_BASELINE` vs `EMPTY_TOLERANCE_INTERVAL`). "Correctly refuses" becomes an assertable outcome rather than a convention each framework invents.

**Consumer-visible shape change (additive).** `risk_driven_sizing` cases now carry `sizing_gate` (`ADMIT` on every previously-published case, `REFUSE` on the four new ones) and refusals carry `refusal_category`. Both are binding fields, so a framework consuming this suite must assert them and will report a coverage gap until it does. That is the intended mechanism, not a regression.

Companion §4.3.4 is new, stating the zero baseline's consequences explicitly: the effective rate is exactly 0 at every `n` and confidence, derivation degenerates but stays defined, and sizing has no answer and must decline the design rather than clamp `p₀` to something small. No formula changes.

Also fixed: `manifest.json` had been carrying `fixtureVersion` **0.8.5** since that release — the cases had not changed, so nobody regenerated it, and five releases of consumers vendored a manifest misdescribing its own version. It now reads 0.10.13. The manifest also gains `familyMandatoryRationale`, recording why the mandatory roster is unchanged and which obligation deliberately sits outside it.

## [0.10.12] — 2026-08-10

**A postcondition says who stated it, and a verdict record says what its
inputs are.** Two additive facts, carried in one turn of the loop so the
schemas move once.

*Postcondition provenance.* A standings row gains an optional
`provenance`: `criterion` for a postcondition the criterion states, asserted
of every input; `input` for one an input's own expected values state,
asserted only against that input. Both are postconditions — they differ in
who stated them, and their denominators differ accordingly, which is why a
consumer that lists them together shows one figure out of six beside
another out of twelve with nothing to explain it. Absence means
`criterion`, so every emission already in the field keeps its present
meaning and no consumer needs a migration. Added to
`mavai-explore-1` and `mavai-optimize-1`; `mavai-baseline-1` defers to the
exploration schema for the standings shape and needed no change.

*Verdict record inputs.* `schema/verdict-1.6.xsd` adds an optional
`<inputs>` element, one `<input>` per input with its structural index and a
bounded excerpt, and the same optional `@provenance` on a standings row.
Every other interchange format has carried an inputs block for some time; a
verdict record could not, so a verdict report named the document a failure
came from by its index and nothing else. Stated for every input, not only
the ones that failed. Both additions are optional: a 1.5-shaped record is a
valid 1.6 record.

Worked examples: `explore-typical.yaml` states both provenances, including
an input postcondition whose denominator is that input's samples alone, and
`verdict-1.6-typical.xml` states the inputs block and both provenances. The
pre-amendment examples are untouched and still validate — absence remains
the shape most records have.

A note on the word, since the verdict record now carries it twice: a
`<provenance>` element describes the run, the `@provenance` attribute
describes a postcondition. They sit at different positions and ask the same
question of different subjects — where did this stated thing come from —
which is why the family spells both the same way.

## [0.10.11] — 2026-08-10

**The baseline schema ships in the bundle.** `mavai-baseline-1` has been the
family's one baseline format since 0.9.0, and its worked examples have
travelled in every interchange asset since — but the schema itself never
did. The commit that introduced it says *publish*, and the packaging step
was missed, so a consumer following the release could obtain the format's
examples and not the format. It is in the bundle from this release; the
copies vendored downstream were taken from the repository rather than from
an asset, whatever their notes say.

The interchange validator now checks the bundle against the directory in
both directions — a schema present but unpackaged, a packaged name that does
not exist — so the next format cannot be published everywhere except in its
own release asset. It runs before packaging in the release workflow, so the
release fails rather than shipping short.

**An input can say what it is (additive).** A report could name an input
only where that input had failed. `inputExcerpt` rides on
`failureDistribution` entries, so a document that behaved had nowhere to
state what it was, and a reader met a table naming one row and leaving five
blank — asymmetry that reads as missing data rather than as a fact about
which inputs failed.

Every artefact may now state **`inputs`**: one entry per input the run drove,
each carrying the `inputIndex` that failure entries already use and an
`inputExcerpt` of the same shape and bound. Optional and additive in
`mavai-explore-1`, `mavai-optimize-1` and `mavai-baseline-1` — absent in
pre-amendment emissions, and a consumer reads absence as *not stated* and
renders the report it renders today.

Informational throughout. Nothing here is identity: that remains the inputs
fingerprint, which is why an emitter may state a document's name without
its path. Consumers correlate by `inputIndex`, never by matching excerpts.

The worked examples show both: the three `*-typical` documents state the
block, and the `*-minimal` ones do not.

## [0.10.10] — 2026-08-07

**A failed delivery says so (additive).** A trial that never received a
response and a trial that received one and failed it are different findings
that have, until now, been serialised identically: both a failed trial, both
a `failureDistribution` entry, the delivery cause travelling as free text in
the same `condition` field a declared contract condition uses. So a run in
which nothing was ever measured presented exactly like a run in which
everything was measured and found wanting — a 0.0 pass rate across four
configurations, diagnosable only by reading raw artefacts.

Every failure entry may now state **`kind`**: `delivery` or `evaluated`.
Optional and additive — absent in pre-amendment emissions, and a consumer
reads absence as *not stated*, never as "evaluated". The arithmetic is
untouched: a failed delivery remains one failed trial counted against every
criterion, and this states what kind of failure it was, not how much it
counts. There is deliberately **no second count** of delivery failures: a
consumer sums the delivery-kind entries, which is a trivial aggregate over
stated counts, where a separate field would be a second source of one truth
free to disagree with the first.

A delivery entry's `condition` carries its **cause**, from a closed
vocabulary the schemas enforce: `unreachable`, `client-deadline`,
`peer-timeout`, `server-error`, `unusable-response`. Free text is refused
there — a cause that is not groupable is not countable, and one that
interpolates an endpoint or a provider message is not an identity at all
(area rule 6). The two timeout senses are separate tokens on purpose:
`client-deadline` says *this framework stopped waiting*, which only a
framework holding its own deadline may claim, and `peer-timeout` says the
peer stated that it did. One `timeout` token would have blurred them the
moment client deadlines arrived, which they now have
(`DIR-FAM-TIMEOUT-client-deadline`).

`mavai-explore-1`, `mavai-optimize-1` and `mavai-baseline-1` all carry the
amendment — one entry shape across the family, since an amendment reaching
only the format a given report happens to read is how the last one went
unnoticed. In the baseline format `kind` sits beside the existing `reason`
and is orthogonal to it: `reason` is the Companion's §1.4.5a axis over
trials that *were* evaluated, and a delivery entry states none, having never
reached evaluation. Widening that enum instead would have put a transport
fact on a companion-owned axis.

`schema/verdict-1.5.xsd` adds the optional `@kind` on a failure-distribution
`<check>`; 1.4 stays published and a 1.4-shaped check is a valid 1.5 check.
The cause vocabulary is documented rather than typed there, because the
constraint is conditional on `@kind` and XSD 1.0 cannot state a
co-occurrence constraint — a simpleType nothing referenced would imply an
enforcement the schema does not perform.

Worked examples: `explore-nothing-delivered.yaml` (the incident's shape —
every sample undelivered, three causes, all standings skipped) and
`explore-mixed-delivery.yaml` (both kinds in one run, counts still summing
to `failures`), plus `verdict-1.5-typical.xml`. The pre-amendment examples
are unchanged and remain valid, which is the absent-kind case.

**The services format gains `deadline-ms` (additive).** `mavai-services/1`
admits the reader's own deadline on a `language-model` service — how long it
waits for one response before recording a failed delivery, in whole
milliseconds, bounding the whole exchange rather than the connection. It is
a distributional factor and therefore identity: a shorter deadline converts
slow-but-delivered responses into failed deliveries. The schema states no
upper bound; what the format requires is that a reader ship a *finite*
default and record it resolved, not that the number be small.

## [0.10.9] — 2026-08-05

**The author can name a configuration (additive).** A configuration's
identity is derived from its factor *values*, so grid points sharing a long
common prefix — three system prompts all opening "You are an information
extraction system" — are identical in their readable half by construction,
separated only by a digest. A reader comparing them learns nothing from the
name. `mavai-explore-1` therefore gains **`configurationName`**: the
author's name for what the configuration *is*, stated on the grid entry
rather than derived from its values.

Optional and stated only when authored. A consumer showing a configuration
to a reader shows this when present, and otherwise falls back to whatever it
derives from `configuration` — never to an empty name, which is why the
empty string is refused rather than treated as absence. Bounded at 256
characters like every other displayable value. It is prose: it carries no
uniqueness guarantee and never becomes identity, so two configurations may
state the same name and remain two configurations.

**`configuration` is no longer described as a display name.** It never was
one — it is emitter-derived identity, and calling it a display name left two
fields claiming the reader's eye once a name existed beside it. The
description now says what the field is; nothing about its type, its
`binding` class, or any emitted value changes.

Specified in the orchestrator catalog's `MAVAI-EXPLORE-FORMAT.md`
(amendment 2026-08-05, `DIR-FAM-PROVENANCE-factor-sources`). Additive: a
pre-amendment document validates unchanged, and no emitter is obliged to
adopt the field.

## [0.10.8] — 2026-08-03

**Zero-trial worked example corrected (additive).** The
`baseline-zero-trials` example stated `observedPassRate: 0.0` beside a
null `wilsonLowerBound`. A rate is not stateable at zero trials, and
asserting one from the same non-evidence that makes the bound null is the
confusion the null was introduced to prevent — so the field is now absent
in that document, value-or-absent as the latency percentiles already are.
Found by baseltest's emitter-conformance suite, whose writer omits it.

The schema is unchanged: `observedPassRate` was never in `required`, so
both spellings validate. Only the example was inconsistent with what a
conformant emitter produces, which is precisely what a worked example
must not be.

## [0.10.7] — 2026-08-03

**Baseline interchange schema published (additive).** The family's
baseline (measure) artefact gains its first machine-checkable form:
`schema/mavai-baseline-1.schema.json`, plus five worked examples in
`inst/interchange/` and validation wired into
`scripts/validate_interchange.R`. Until now this repository published
schemas for `mavai-explore-1`, `mavai-optimize-1` and the verdict XSD
set, but nothing for the one artefact that is *read back* — by a
resolver, to derive a regression threshold — so it was the only
interchange surface with no published contract.

`mavai-baseline-1` supersedes the three per-framework dialects
(`baseltest-baseline-2`, `punit-baseline-3`, `feotest-spec-1`) under
`DIR-FAM-BASELINE-interchange-standard`. Because it is read back rather
than only displayed, it carries identity that is *compared*: the tuple
`(serviceContractId, serviceName, covariateProfile, inputsIdentity)`, no
element of which keys a record alone. Per-criterion it states `trials`,
`successes`, `observedPassRate` and a one-sided `wilsonLowerBound` at the
record's `confidenceLevel` — a characterisation of the recorded evidence,
never an acceptance threshold — with `contentFingerprint` over the whole.

The examples pin what a schema cannot: the perfect baseline states
`0.9737` where a test at the same sample size would derive `0.9323`,
because the test side applies the §4.3.2 two-step and the measure side
does not; the zero-trials document states a **null** bound rather than
omitting it, so "no evidence" stays distinguishable from "field absent".
Supporting that required teaching `read_yaml_as_json` explicit nulls
(YAML null → R `NULL` → jsonlite `{}` had failed validation as an
object) — this is the first interchange format to state one.

No denominator policy appears anywhere in the schema: the Companion
withdrew the per-criterion policy in 2026-05 (§1.4.5a), so `trials` is
the full sampling and a trial that produced no testable value is a FAIL
distinguished by its *reason*. The generators in this repository still
carry the withdrawn construct; correcting them is its own change
(`DIR-FAM-DENOMINATOR-policy-withdrawal`), as is amending
`inst/cases/baseline_object.json` to carry the new fields.

Additive: no existing suite, schema or fixture value changes.

## [0.10.6] — 2026-07-31

**Base configuration stated in the explore schema (additive).** Entry
backfilled 2026-08-03; the version shipped without one. An explore
corpus is a base configuration plus configurations overriding some of
its factor values, but every emitted document carries its own
fully-resolved factor set, so the overlay structure is lost at
serialisation and consumers were left inferring which configuration the
sweep was built around — inference that provably cannot recover it,
since a cross-product design is balanced and every corner reads equally
well as the base. `mavai-explore-1` therefore gains **`baseConfiguration`**,
stated only on the base and only as `true`
(`DIR-FAM-BASE-configuration-marker`), with `explore-typical.yaml`
updated and schema tests extended.

## [0.10.5] — 2026-07-29

**Format corpus: named path anchors (additive).** Both format schemas
admit the top-level **`roots:`** block added by the 2026-07-29
named-path-anchors spec amendment (`DIR-FAM-ROOTS-named-path-anchors`):
named anchors for file-referencing positions — names matching
`[a-z][a-z0-9-]*`, values relative directory paths — referenced as
`@<name>/…` from file-sourced parts. The **`mavai-services/1`** schema
additionally gains the format's first file-referencing position:
`system-prompt:` accepts **`{file: <path>}`** (UTF-8 text; the resolved
string is the covariate exactly as if inline), in the baseline
configuration and in exploration deltas alike. Structural constraints
pinned schema-side: non-empty block, name pattern, non-empty relative
values (the POSIX absolute spelling refused by pattern; loaders refuse
every spelling), and the non-empty `file:` value. Everything the schema
deliberately accepts — `@` reference resolution, undeclared-reference
and dead-declaration refusals, directory existence, the
`MAVAI_ROOT_<NAME>` override (environment behaviour, outside the corpus)
— is loader obligation, manifest-carried. New structural categories
`roots-block-malformed`, `roots-name-shape`, `roots-value-malformed`,
`lm-system-prompt-file-malformed`; new semantic categories
`roots-reference-undeclared`, `roots-dead-declaration`,
`roots-directory-missing`, `services-roots-reference-undeclared`. Two
`valid/` cases exercise roots over text and media parts (contract) and
the prompt-file form with and without a root (services); one new corpus
asset (`system-prompt.txt`). This release is the dependency floor for
the framework implementations of the amendment (baseltest first).

## [0.10.4] — 2026-07-29

**Format corpus: the graded set claim (additive).** The
`mavai-contract/1` schema admits the composite **`set-of:`** form,
added by the 2026-07-29 graded-set spec amendment
(`DIR-BAS-FORMS-set-of`): required members, tolerated members with a
`min-present:` floor (a distinct-member count, or an explicit `N%`
resolved by floor exactly as `optional-slack:`), and `refuse-extras:`
defaulting true. **Membership semantics — a set is a set (owner
ruling)**: declared lists and the selection are judged as sets,
duplicates collapsing to one entry; an operand duplicate is a loader
warning (informational), never a refusal, pinned by the
`contract-set-of-duplicate-member.yaml` valid case. `optional:` is
structurally required on the composite operand — a `set-of:` without
it states `equals-set:`/`contains-set:` and is refused naming the
sharper form. New structural categories `set-of-without-optional`,
`set-of-min-present-malformed`; new semantic categories
`set-of-lists-overlap`, `set-of-min-present-bounds` (excess and
saturated floors, one file each). Two `valid/` cases exercise the full
spelling, the percentage floor, `refuse-extras: false`, the
pure-subset claim, and per-input use. This release is the dependency
floor for the baseltest implementation.

## [0.10.3] — 2026-07-29

**Release packaging fix (no content change).** The release workflow's
interchange bundle listed the verdict XSDs by hand (1.0–1.2) and
globbed only YAML worked examples, so the v0.10.1 and v0.10.2
`interchange-*.zip` assets silently omitted `verdict-1.3.xsd`,
`verdict-1.4.xsd`, and their typical XML records — the releases'
own headline deliverables. The workflow now globs every
`verdict-*.xsd` revision and both YAML and XML worked examples. No
schema, corpus, or fixture content changes; this release exists so a
complete interchange bundle is published under an immutable tag —
consumers of the standings schemas should pin ≥ 0.10.3.

## [0.10.2] — 2026-07-28

**Interchange schemas: structured standings rows (additive).** Realises
`DIR-FAM-STANDINGS-structured-rows` (owner feedback from the first
realistic extraction report); fixtures untouched. Standings rows may
state their structure beside the unchanged `check` identity — `path`
(the by-path grouping key, never derived from the name), `form`, a
bounded `expected` excerpt — plus `observed` obtained-value exemplars
(`{excerpt ≤256, count, held}`, failing first, emitter-capped, with an
`elided` remainder). `schema/verdict-1.4.xsd` adds the row attributes
and `<observed>` children (1.3 stays published; a 1.3-shaped row is a
valid 1.4 row); both JSON Schemas gain the additive row properties;
worked examples exercise the structure including a failing exemplar,
and `verdict-1.4-typical.xml` joins the validated set. Negative tests:
an exemplar without `held` and an over-bound excerpt are refused; a
restamped unstructured 1.4 record remains valid.

## [0.10.1] — 2026-07-28

**Interchange schemas: the postcondition standings (additive).** Realises
the interchange side of the 2026-07-28 standings-consumption rulings
(`DIR-R-STANDINGS-interchange-schemas`, following
`DIR-REP-STANDINGS-rendering`); the statistical fixtures are untouched.

- **`schema/verdict-1.3.xsd`** — a new verdict revision beside 1.2
  (namespace unchanged). The record gains an optional first-class
  `<postcondition-standings>` element: one `<criterion>` per criterion
  carrying standings, with an optional verbatim `optional-slack`
  attribute (`"2"` a count, `"20%"` a percentage; absent iff undeclared)
  and `<row>` children stating input index, bounded check identity, a
  **required** `optional` flag, the passed/failed/skipped counts, and the
  observed fraction. Descriptive by construction — the element offers no
  place for an interval, threshold, or per-check verdict. 1.3 emitters
  do not write the transitional `postcondition-standings:*` environment
  entries. The deferred decision-rule cutoff attribute does **not** ride
  this revision (owner ruling 2026-07-28: standings only).
- **`schema/mavai-explore-1.schema.json`** — the per-criterion
  `standings` block (binding when present, additive): optional verbatim
  `optionalSlack`, required `rows` with
  `inputIndex`/`check`/`optional`/`passed`/`failed`/`skipped`/`observedFraction`.
  Pre-amendment documents remain valid.
- **`schema/mavai-optimize-1.schema.json`** — the identical block on each
  iteration's per-criterion statistics, per the identical-statistics-shape
  rule (the definition is duplicated per file deliberately: frameworks
  vendor each schema as a self-contained file).
- **Worked examples** — `explore-typical.yaml` and `optimize-typical.yaml`
  gain standings blocks (including a marked-optional check and a declared
  slack); new `verdict-1.3-typical.xml` with a populated standings
  element. `scripts/validate_interchange.R` now also validates the
  verdict XML examples against their XSDs (via `xml2`, skipped with a
  notice where absent); negative tests cover a row missing `optional`, a
  bare-fraction slack, and element absence remaining valid.

## [0.10.0] — 2026-07-27

**Format corpus: the partial-credit and default-view amendments
(breaking).** Realises the two 2026-07-27 spec amendments
(`DIR-FAM-EXPECTED-partial-credit`, `DIR-FAM-FORMS-default-view`) in the
`mavai-contract/1` schema and corpus. Partial credit: postcondition
entries (global and per-input) admit `optional: true` (the literal
`true` only — `optional: false` is refused, mirroring `is-null:`'s
operand discipline), criteria admit `optional-slack:` (non-negative
integer count, or an explicit `N%` string resolved by floor; a bare
fraction is refused), and `optional:` on a `parses:` form is refused as
inert. New structural categories `optional-slack-malformed`,
`optional-operand`, `optional-on-parses`; one `valid/` case exercises
both slack spellings and the double opt-in. Default view: `path:` no
longer structurally requires `in:` — a path-bearing check omitting
`in:` resolves to the criterion's single `parses:` view, else the sole
declared transform, else a semantic load refusal (new category
`default-view-unresolvable`); a path-less check omitting `in:` judges
`raw` exactly as before. Two `valid/` cases exercise the two resolution
tiers. **Breaking:** the structural category `path-without-in` is
retired — its shape is now structurally admitted and its corpus file is
reworked as `default-view-no-views.yaml` under the semantic
`default-view-unresolvable` category — so consumers' binding-obligation
diffs change shape. The postcondition standings (the amendments' other
half) are output-artefact semantics and do not touch these authoring
schemas. This release is the dependency floor for the framework
implementations (baseltest first). Folds in the unreleased 0.9.6 below.

## [0.9.6] — 2026-07-27

**Format corpus: RFC 9535 path correction (fix).** The value-comparison
corpus files addressed hyphenated fields through member-name shorthand
(`$.instalment-fee`, `$.tax-rate`, `$.term-months`, `$.cancellation-date`)
— but RFC 9535's grammar does not admit `-` in shorthand names (name-char
is ALPHA / DIGIT / `_` / ≥U+0080), so a strictly conformant engine refuses
the corpus's own valid case. Surfaced by punit's CTS-validated path engine;
lenient third-party engines (e.g. Python's `jsonpath_rfc9535`) accept the
old spelling, which is how it went unnoticed. The paths in
`contract-value-comparison-scalar.yaml` and `is-null-operand.yaml` now use
bracket selectors (`$['instalment-fee']`); no schema, manifest category, or
expected-outcome change. Also refreshes the stale pre-amendment comment in
`path-on-non-string-form.yaml`.

## [0.9.5] — 2026-07-27

**Format corpus: the boolean comparison form (additive).** The
`mavai-contract/1` schema admits `is: <bool>` — boolean identity, added by
the 2026-07-27 boolean-comparison spec amendment
(`DIR-FAM-FORMS-boolean-comparison`): the subject must be JSON
`true`/`false` itself (never the strings `"true"`/`"false"` or the numbers
1/0), the operand is strictly a boolean, and the form is universal over a
multi-valued selection like the other scalar value forms. One `valid/`
corpus case exercises it (true/false, wildcard selection, per-input use);
one `invalid/` case pins the new structural category
`is-operand-not-boolean` (`is: "true"` refused). This release is the
dependency floor for the baseltest implementation.

## [0.9.4] — 2026-07-27

**Format corpus: the scalar value-comparison case isolated to one
criterion (corpus-defect patch; schema outcomes unchanged).** baseltest's
adoption of v0.9.3 — the corpus's first consumer for the value-comparison
forms — surfaced that `contract-value-comparison-scalar.yaml` declared two
criteria *and* a per-input `expected:` entry, which the specification's
single-criterion rule refuses (a semantic rule the schema deliberately
does not express, so `validate_formats.R` could not catch it). The case
now carries one criterion, with the raw-judging `not-equals` form beside
its `postconditions:` list. Second live exercise of the corpus-defect
triage discipline, after the v0.9.2 max-iterations isolation.

## [0.9.3] — 2026-07-27

**Format corpus: the value-comparison forms (additive).** The
`mavai-contract/1` schema admits the deterministic value-comparison
postcondition forms added by the 2026-07-27 spec amendment
(`DIR-FAM-FORMS-value-comparison`): the numeric comparison sextet
`eq`/`ne`/`lt`/`le`/`gt`/`ge` (decimal semantics, number or numeric-string
operands), `not-equals`, `equals-ci`, `is-null` (operand `true` only), and
the collective set forms `equals-set`/`contains-set`/`count-equals`, which
require an `in:` naming a declared view plus a `path:` (expressed
structurally via the entry's dependent schemas). The corpus gains two
`valid/` cases (the scalar family; the set family, each form exercised
including per-input use) and four `invalid/` cases with new categories,
all structural: `set-form-without-path`, `value-operand-malformed`,
`is-null-operand`, `set-operand-empty`. The manifest registers the
categories against the mandating spec section. This release is the
dependency floor for the baseltest and punit implementation directives
(`DIR-BAS-FORMS-value-comparison`, `DIR-PU-FORMS-value-comparison`).

## [0.9.2] — 2026-07-25

**Format corpus: the max-iterations cases isolated to their category
(additive-scale patch; corpus content changed, schema outcomes did not).**
baseltest's format-conformance adoption — the corpus's first consumer —
surfaced that the two `optimization-max-iterations-*` cases omitted the
`stepper-config:` their stepper's factory requires, so a loader refused
before reaching the category under test. Each case now carries a complete,
valid entry except for its one defect. First live exercise of the
corpus-defect triage the conformance loop exists for.

## [0.9.1] — 2026-07-25

**Declarative format schemas and conformance corpus hosted (additive,
non-statistical).** This repository takes on a second, distinct oracle duty:
beside the methodology pair (Statistical Companion ↔ `inst/cases/`), it now
hosts the format pair — JSON Schemas (draft 2020-12) for the family's
declarative authoring formats `mavai-contract/1` and `mavai-services/1`,
with a 74-file conformance corpus (`valid/` files that MUST load, `invalid/`
files that MUST be refused, one per refusal category) and a manifest
classifying every expectation binding vs informational and every refusal
structural vs semantic, under `inst/formats/`. Releases gain a third asset,
`formats-vX.Y.Z.zip`. **Publication channel only**: the prose format
specifications are canonical in the family's requirements catalog and are
not published; these artefacts are family engineering infrastructure the
implementing frameworks conform to, not a public standard. Nothing here is
computed in R; no statistical authority is claimed. Build step:
`scripts/validate_formats.R` (schema compilation, corpus-vs-manifest
validation, run by testthat and the release workflow); the testthat file
adds the two-way coverage check and refusal cases.

## [0.9.0] — 2026-07-17

**Interchange `failureDistribution` redesigned (breaking to the section's
shape; the `mavai-explore-1` / `mavai-optimize-1` version ids are deliberately
reused — no framework emitter has shipped against the published schemas, so
there are no external consumers to migrate).** The check-name-keyed mapping is
withdrawn: emitters that derived keys from input content produced mapping keys
past YAML's 1,024-character implicit-key limit, making faithfully emitted
artefacts unparseable. The section is now a *sequence* of entries
`{condition, count, inputIndex?, inputExcerpt?}` — `condition` is the
violating condition's bounded identity (≤ 256 characters, never embedding
input or response content), per-input attribution travels structurally in
`inputIndex`, and `inputExcerpt` is a bounded informational excerpt. Both
schemas and all worked examples are updated. Authority: the family catalog's
interchange key-discipline amendment of 2026-07-17.

**Interchange validation build step.** `scripts/validate_interchange.R`
compiles each interchange schema under ajv (draft 2020-12) and validates
every worked example against its schema; `tests/testthat/test-interchange-schemas.R`
drives it and adds refusal cases, and the release workflow runs it before
packaging the `interchange-vX.Y.Z.zip` asset, so an invalid schema or a
drifted example can no longer ship. New Suggests: `jsonvalidate`, `yaml`.

## [0.8.6] — 2026-07-15

**Interchange schemas hosted (additive, non-statistical).** This repository
now additionally publishes the mavai family's experiment interchange
artefacts: JSON Schemas for `mavai-explore-1` (one document per explored
experiment configuration) and `mavai-optimize-1` (one document per optimize
run) in `schema/`, with conformant worked examples in `inst/interchange/`.
Releases gain a second asset, `interchange-vX.Y.Z.zip`, alongside the
statistical cases bundle. **Publication channel only**: the formats are
specified canonically in the family's requirements catalog, nothing here is
computed in R, and no statistical authority is claimed — see
`inst/interchange/README.md`. The statistical cases and their schema are
untouched.

**Verdict XML schemas hosted (additive, non-statistical).** The verdict
interchange XSDs (`verdict-1.0/1.1/1.2.xsd`) join `schema/` under the same
publication-only terms, replacing their previous split existence (a private
canonical copy and a punit-embedded copy that had drifted in comments —
reconciled to one text). All schemas are also served at the documentation
site under `/schema/`, and ship in the `interchange-vX.Y.Z.zip` release
asset.

## [0.8.5] — 2026-07-11

**New suite: `risk_driven_sizing.json` (additive).** Materialises
companion §5.4.1 (new in companion 1.4.0): self-consistent power for
baseline-derived thresholds, where the acceptance floor
`WilsonLower(p0, n, 1−α)` moves with the test's own sample size.
Thirteen cases in three groups, discriminated by the `approach` field:

- `required_n` — smallest n meeting a target power for a declared
  minimal acceptable rate, with the floor and achieved power at that n;
  includes the companion's two computed examples (0.87/0.84/0.95/0.80
  → 891; the 0.96/0.93 scenario walk-through → 405) and parameter
  sensitivity around them.
- `power_at` — floor and power at candidate sample sizes, including the
  walk-through's table rows and the case pinning that the §5.4
  closed-form seed (n = 826) underpowers the worked example.
- `detectable_rate` — the inversion (largest tolerable rate detectable
  at a fixed n, bisection to 1e-10), including round-trips at the
  required-n answers.

The suite is **not** in the family-mandatory tier: it binds a framework
when it adopts risk-driven sizing (baseltest first, per
`DIR-BAS-SIZING-risk-driven` in the orchestrator). Defined for
`minimum_acceptable_rate < baseline_rate` only — the generators refuse
the over-reach regime. New exported helpers `power_self_consistent()`,
`required_n_self_consistent()`, `detectable_rate_self_consistent()`.
No existing suite changed. Also carries the companion at 1.4.1 (§5.4.1
new section; §6 operational-approaches taxonomy reconciliation; Type
I/II plain-language definitions).

## [0.8.4] — 2026-07-10

**New suite: `regression_decision.json` (additive).** Publishes the
composed §3.4 decision rule for the regression (baseline-derived)
procedure as a first-class conformance target: end-to-end scenario
cases `(baseline_successes, baseline_trials, test_samples, confidence,
observed_successes) → (threshold_real, wilson_lower, cutoff_integer,
displayed_rate, achieved_size, verdict)`, with `PASS iff K ≥ c`,
`c = ⌈n_test · p*⌉`. Thirteen cases: the §3.4 worked example
(p̂ = 0.951, n_test = 100 → p* ≈ 0.902124, c = 91, achieved size
≈ 0.024986) with `K = c` / `K = c − 1` boundaries, small-n
discretisation cases where the real-valued bound and the integer
cutoff disagree materially, the perfect-baseline `k = n` edge
(§4.3.2 effective-rate guard), a compliance-procedure sibling group
(test-side Wilson lower bound vs a declared threshold, §3.2/§3.6),
and a conflation-detector pair — one observation shared across both
procedures with opposite verdicts (`K = c = 91` passes the regression
rule; the same count read compliance-style against the same derived
value fails), so a framework applying the compliance rule on the
regression path fails the suite even though every component
computation is arithmetically conformant. Tolerance 1e-10; `procedure` field
distinguishes the two rule families. New generator
`generate_regression_decision_cases()`.

**New generated artefact: `manifest.json` (additive).** A conformance
coverage manifest generated alongside the suites (never
hand-maintained), `manifestVersion` 1: per-suite case rosters,
**binding vs informational** expected-field classification authored in
the generators, per-suite MD5 content hashes, and the oracle-declared
**family-mandatory tier** — `wilson_ci`, `wilson_lower`,
`threshold_derivation`, `verdict`, `latency_percentile`,
`latency_threshold`, `regression_decision`. Downstream frameworks
diff the set of `(suite, case, binding-field)` assertions they
actually make against (family-mandatory ∪ committed scope), making
field-selective assertion inside a nominally covered suite
machine-detectable. New generator `generate_manifest()`, invoked at
the end of `scripts/generate_all.R`.

**Binding-status clarification (no content change):**
`threshold_derivation.json`'s `cutoff_integer` and `achieved_size`
have been published since the suite's introduction but were consumed
by no framework — the blind spot that let a decision-rule deviation
ship. The manifest now classifies them **binding**; conformance tests
must assert them. Existing suites are otherwise unchanged.

Tracked by `DIR-DECISION-RULE-CONFORMANCE-family` in the orchestrator;
the manifest is Stage 1 of `DIR-CONFORMANCE-COVERAGE-MANIFEST-family`,
riding this release per the owner decision of 2026-07-10.

## [0.8.3] — 2026-07-09

**New suite: `latency_percentile_minimums.json` (additive).** Publishes
the family standard for empirical-latency-percentile minimum sample
sizes, closing a three-way implementation drift (companion §12.5.2 says
the p50 emission minimum is 5; punit's emission gate and the
orchestrator catalog said 1; feotest already said 5). Two case groups,
distinguished by the `approach` field:

- `emission_non_degeneracy` — the §12.5.2 minimums (5/10/20/100 for
  p50/p90/p95/p99) governing whether a percentile may be emitted in
  experiment artefacts and verdicts at all.
- `bound_existence` — the §12.5.2.1 minimums
  (`n_s ≥ ⌈log α / log p⌉`, Wilks) for a non-saturated
  distribution-free upper bound at confidence 0.95 and 0.99.
  Judgement-time minimums for latency-criterion evaluation, not
  emission rules.

All values are integers; suite `tolerance: 0` (exact equality). New
exported helper `latency_bound_existence_min_samples()`; the emission
values come from the existing `latency_min_samples()`. No existing
suite changed. Tracked by `DIR-PERCENTILE-MINIMUMS-family` in the
orchestrator.

## [0.8.2] — 2026-05-30

**First release from `mavai-org/mavai-R` — the javai → mavai rebrand
(metadata only).** This is the first tagged cut under the new brand. The
published docs (Statistical Companion, Glossary, Distributional
Contracts, Model Overview, README, PDF footer), the schema `$id`
(`github.com/mavai-org/mavai-R/...`), and the R package name
(`javair` → `mavair`) now carry the mavai brand. **No fixture content,
shape, expected values, tolerances, or schema *structure* changed** —
only the schema's `$id` identifier string and surrounding documentation.
Conformance behaviour is unaffected; downstream frameworks need not
re-pin for the rebrand. (Old `javai-org/javai-R` release URLs continue to
301-redirect here.)

**Documentation-only string cleanup on `baseline_object.json`.**

Statistical Companion §1.5 was revised (companion doc 1.3.4 → 1.3.5):
the §1.5.5 *accumulation* construct was withdrawn and the long-term-
monitoring framing of baseline indexing removed, while baseline
indexing itself was retained and stated precisely (the index is the
service-contract identity plus the resolved covariate values; the
factor record is provenance). None of this was ever implemented as
fixture data, expected values, schema, or generator logic — only as
descriptive strings. This patch re-words the `baseline_object`
suite/case `description` and `method` strings to match. No inputs,
expected outputs, tolerances, numerical values, case set, or schema
change; conformance behaviour is unaffected. Downstream frameworks
need not re-pin.

## [0.8.1] — 2026-05-19

**Saturation discipline on `latency_threshold_bootstrap.json`.**

Per Statistical Companion §12.4.2 — a one-rung patch on the bootstrap
conformance fixture so downstream frameworks can honour the
saturation discipline against the published reference data.

### Changed

- **`inst/cases/latency_threshold_bootstrap.json`** — every case's
  `expected` block gains two new fields per **Statistical Companion
  §12.4.2** (saturation discipline): `k_raw` (the unclamped binomial-
  derived rank `qbinom(1 - alpha, n, p) + 1`) and `saturated` (TRUE
  iff `k_raw > n`). When `saturated` is TRUE the published `rank` and
  `threshold` are advisory at the saturation ceiling (`rank = n`,
  `threshold = t_{(n)}`) and MUST NOT be presented as exact bounds
  on Q(p); the suite description now states this explicitly.
  Consumers must branch on `saturated` before treating `threshold`
  as inferential. Of the four published cases, `lognormal_n200_p99`
  is saturated (`k_raw = 201` against `n = 200`); the other three
  are not (`k_raw == rank`). Per
  `DIR-LATENCY-SATURATION-FIXTURE-javai-R.md`. Downstream:
  `LatencyThresholdDeriver` in `punit` already exposes the saturation
  flag on its `Threshold` record (punit#192); the punit conformance
  test will be extended to assert against the new fields under a
  follow-on punit directive. `feotest` follows under its own
  directive.

### Added

- New helper `latency_threshold_binomial_rank(n, p, confidence)` in
  `R/latency.R` returning `{k_raw, saturated}`. `latency_threshold_derive()`
  is unchanged — the saturation-discipline fields stay localised to
  the bootstrap suite's generator.

---

## [0.8.0] — 2026-05-14

**Multi-criteria model fixtures. Lands five new formula-value suites
and an in-place extension of `threshold_derivation.json` per the
criterion-decomposition model of Statistical Companion v1.3
(§§1.4–1.5, §10).**

This release is the formula-value half of the conformance contract
named in §10.6: arithmetic agreement between downstream framework
computations and the javai-R oracle. The calibration-fixture half
(achieved Type-I rates, achieved power, achieved family-wise rates
under stated dependence regimes) is named in §10.6 as future work and
will land in a subsequent release.

Per `DIR-MULTI-CRITERIA-FIXTURES-javai-R.md` in the orchestrator.

### Added

- **`inst/cases/criterion_verdict_observational.json`** — per-criterion
  verdict cases for observational criteria (§1.4.5), with the §1.4.5a
  two-policy denominator enum. The effective denominator `n_c` is the
  policy-derived field; cases include a policy-difference pair where
  the same raw counts yield PASS under `CONDITIONAL_ON_EVALUABLE` and
  FAIL under `MARGINAL_COUNT_UNEVALUABLE_AS_FAIL`.
- **`inst/cases/criterion_verdict_inferential.json`** — per-criterion
  verdict cases for inferential criteria, partitioned by procedure
  (REGRESSION decides on the integer cutoff `K_c >= c` per SC-RU-02;
  COMPLIANCE decides on the Wilson lower bound exceeding `p_req`).
  Three-strand verdict (`statistical`, `observed_rate_status`,
  `operational_caution_category`) plus p-value method/tail metadata.
- **`inst/cases/composite_verdict.json`** — composite-verdict
  aggregation per §1.4.6 and SC-RU-05: composite PASS / FAIL /
  INCONCLUSIVE plus the procedure-split envelopes
  (`false_compliance_envelope` over compliance criteria,
  `false_degradation_signal_envelope` over regression criteria).
  Observational criteria contribute to neither envelope.
- **`inst/cases/baseline_object.json`** — canonical baseline objects
  at named points in the index space (factor record, covariate
  profile, expiration window, structural reference) under the locked
  §1.4.5a two-policy enum, with `availability_criterion_ref` for the
  structural-composition pattern. Schema-only fixtures: each case
  carries an empty `expected` block.
- **`inst/cases/multi_criteria_scenario_consult_advice.json`** — the
  end-to-end fixture mirroring §10.3. Four cases: the locked §10.3
  composite-FAIL contract, the passing counterfactual, the paired-
  evaluability / content structural-composition pattern with non-1.0
  `r_obs`, and the cross-policy structural-mismatch refusal. Every
  case carries the §10.6 `conformance_status` metadata block with
  `formula_value_fixtures: passed`, `calibration_fixtures:
  not-published`, `calibration_claim_permitted: false`.

### Changed

- **`inst/cases/threshold_derivation.json`** — every
  `sample_size_first` case gains three new `expected` fields per
  **SC-RU-02**: `wilson_lower_real` (the real-valued Wilson lower
  bound), `cutoff_integer` (the binding decision artefact
  `ceiling(n_test × wilson_lower_real)`), and `achieved_size` (the
  lower-tail false-degradation probability `P_{p_0}(K < c)` under the
  effective baseline rate). The historical `threshold` field is
  preserved as a synonym for `wilson_lower_real`. A new
  `ssf_sc_ru_02_worked_example` case anchors the §3.4 worked-example
  numerics (`p̂ = 0.951`, `n_test = 100`, `α = 0.05` → real-valued
  ≈ 0.902124, cutoff = 91, achieved size ≈ 0.024986).
- **`schema/cases.schema.json`** — relaxed top-level `inputs` /
  `expected` value constraints to accept arbitrary JSON (numbers,
  booleans, strings, nulls, arrays, objects) so the per-criterion and
  scenario fixtures' nested shapes validate. Existing flat-shape
  fixtures continue to validate unchanged. New top-level case fields
  added: `description` (optional), `procedure` (optional, enum).
  `$defs` introduces the two-value denominator policy enum for
  generators that need to validate the enum explicitly.

### Downstream

- `punit` and `feotest` need extending to consume the new suites; see
  `DIR-MULTI-CRITERIA-FIXTURES-punit.md` and
  `DIR-MULTI-CRITERIA-FIXTURES-feotest.md` (forthcoming).

---

## [0.7.0] — Unreleased

**Breaking — `latency_threshold_bootstrap` fixture role change and
shape change.**

`inst/cases/latency_threshold_bootstrap.json` is upgraded from an
*informational* comparison report (R-internal) to a *conformance*
contract for the exact binomial order-statistic upper bound. Both
`punit` and `feotest` will now consume this suite to verify their
implementations agree exactly with `javai-R`'s on the same lognormal
baselines. The bootstrap-vs-binomial comparison content is preserved
alongside as informational fields.

### Changed

- **`inst/cases/latency_threshold_bootstrap.json` shape.** Each case
  now publishes the (ascending-sorted) baseline sample in
  `inputs.baseline_latencies`, alongside `p` and `confidence`. The
  `expected` section gains four conformance fields:
    - `rank` (was `binomial_rank`),
    - `threshold` (was `binomial_bound`),
    - `baseline_percentile` (the raw sample quantile `Q(p)`),
    - `n` (the baseline sample count).
  The fields `bootstrap_upper`, `point_estimate`, and `diff` are
  preserved as informational comparison content and are no longer
  conformance targets. The suite-level `description` documents the
  new role; `method` is rewritten to lead with the binomial
  construction.

- **`scripts/bootstrap_compare.R`.** The generator logic moved into
  `generate_latency_threshold_bootstrap_cases()` in `R/latency.R`.
  The script is now a thin wrapper that produces the markdown
  comparison table for §12.4.4 of the Statistical Companion; JSON
  emission is driven by `scripts/generate_all.R`.

- **`R/latency.R`.** Added the bootstrap-comparison generator plus a
  reusable `bootstrap_upper()` helper. The bootstrap RNG seed is
  fixed (default `seed = 1`) so the informational fields stay stable
  across regenerations.

### Conformance properties

The new conformance fields are integer-valued or are specific
elements of the integer-valued `baseline_latencies` array, so the
suite carries `tolerance: 0` (exact equality), matching the sister
suite `latency_threshold.json`. Per-field precision contract:

| Field                 | Conformance check    |
|-----------------------|----------------------|
| `rank`                | exact integer match  |
| `threshold`           | exact match (equals `baseline_latencies[rank - 1]`) |
| `baseline_percentile` | exact match (`t_{([p·n])}`) |
| `n`                   | exact integer match  |
| `bootstrap_upper`     | informational only   |
| `point_estimate`      | informational only   |
| `diff`                | informational only   |

### Downstream impact

The four existing cases (`lognormal_n200_p95`, `lognormal_n200_p99`,
`lognormal_n935_p95`, `lognormal_n935_p99`) keep their names and
keep the same underlying lognormal draws (the `set.seed(42)` calls
are unchanged), so consumers picking up the upgraded fixture see
the same numerical `binomial_bound` / `binomial_rank` values they
would have read out of the prior shape — only the field names and
the addition of `baseline_latencies` differ.

Downstream maintainers should:

- Pull the upgraded `latency_threshold_bootstrap.json` into their
  test resources (or rely on the conformance-data download
  mechanism).
- Extend their conformance test (`LatencyConformanceTest` in
  `punit`; equivalent in `feotest`) to consume the new shape.

See `REQ-R-bootstrap-fixture-upgrade.md` in each downstream
project's `plan/` folder for per-framework guidance.

### Documentation (shipped alongside the fixture upgrade)

- `docs/STATISTICAL-COMPANION.md` — §1.3 restructured to add a new
  §1.3.1 *Why the Working Approximation is Defensible*, articulating
  the conditions under which the Bernoulli i.i.d. assumption is
  reasonable for LLM testing: a pinned-snapshot model identifier
  (versus a floating alias), fixed system prompt and sampling
  configuration, no conversation state carried between calls, a stable
  input-sampling process, and a single experimental run of bounded
  wall-clock duration. The new sub-section quotes Anthropic's
  documented commitment that every Claude model ID is a pinned snapshot
  and cites Chen, Zaharia & Zou (2023) as the empirical counterweight
  showing that floating aliases do drift across snapshots over months.
  Existing §1.3 material moves unchanged into §1.3.2 (formal
  assumptions and operational threats) and §1.3.3 (developer
  responsibility for trial independence — previously an unnumbered
  sub-section, now numbered to match the §8.3.x convention used
  elsewhere in the document). Bibliography gains entries 17 (Anthropic,
  2026) and 18 (Chen, Zaharia & Zou, 2023).

## [0.6.0] — 2026-05-08

**Breaking — threshold-derivation fixture content and signature change.**

The `threshold_sample_size_first` and `threshold_first_implied_confidence`
generators were not matching the statistical companion: they ignored
their `test_samples` parameter and computed `wilson_lower(k_baseline,
n_baseline, conf)` regardless. The companion's §3.4 / §4.3.2 / §6.3
construction is the one-sided Wilson lower bound at the *test* sample
size, with a two-step compression for the perfect-baseline case. This
release replaces the generators with the companion-correct construction
and regenerates the affected fixture.

Downstream conformance suites (punit, feotest) MUST be updated before
consuming this release. A requirements document describing the migration
exists at `plan/REQ-R-threshold-derivation-test-sample-size.md` in each
consumer repository.

### Changed

- `inst/cases/threshold_derivation.json` — **expected values change for
  every case, and the threshold-first input shape adds a required
  `test_samples` field**. `sample_size_first` thresholds are now derived
  by Wilson lower bound at the test sample size: general case (§3.4)
  uses the baseline point estimate as the formula's centre; perfect-
  baseline case (§4.3.2) compresses the baseline through its own Wilson
  lower bound first, then applies the same Wilson construction at the
  test sample size. New cases sweep `test_samples` to make the new
  sensitivity verifiable from the fixture alone (`ssf_950_of_1000_test50`,
  `ssf_950_of_1000_test200`, `ssf_perfect_baseline_n1000_test100`).
  Threshold-first cases acquire a `test_samples` input.
- `R/threshold.R` — `threshold_sample_size_first(...)` and
  `threshold_first_implied_confidence(...)` rewritten to follow the
  companion. `threshold_first_implied_confidence` gains `test_samples`
  in its signature; the binary search runs against the corrected
  forward construction.
- `R/wilson.R` — adds `wilson_lower_from_rate(p_hat, n, confidence)`
  for the continuous-rate Wilson lower bound that the threshold
  construction needs (the discrete `wilson_lower(k, n, conf)` is now a
  thin wrapper).

### Why

The previous generator effectively published `wilson_lower(baseline)`
under the name "threshold". A test passes (per §5.1) when the
*observed* test rate clears the threshold, and the threshold's role is
to bound the test-side false-positive rate at the configured α. That
calls for a Wilson construction parametrised by `n_test`, not
`n_baseline` — exactly what §3.4 / §3.5 already specified and what the
generators had drifted from. Smaller test samples lower the threshold
(§3.5), which the new fixture demonstrates.

## [0.5.0] — 2026-04-16

**Breaking — latency fixture schema and method change.**

Downstream conformance suites (punit, feotest) MUST be updated before
consuming this release. A requirements document describing the migration
exists at `plan/REQ-R-latency-threshold-binomial.md` in each consumer
repository.

### Changed

- `inst/cases/latency_threshold.json` — **inputs reshaped and method
  replaced**. The `s / sqrt(n_s)` standard-error approximation used to
  derive an upper bound on a baseline percentile has been superseded by
  an exact non-parametric construction: the binomial order-statistic
  upper confidence bound. Input fields changed from
  `{baseline_percentile, baseline_sd, baseline_n, confidence}` to
  `{baseline_latencies, p, confidence}`; expected output fields changed
  from `{raw_upper, threshold}` to `{rank, threshold, baseline_percentile, n}`.
  Tolerance is now zero (the expected threshold is always an exact order
  statistic of the integer-ms baseline).
- `inst/cases/latency_percentile.json` — summary cases drop the sample
  standard deviation (`sd`) field. `mean` and `max` remain. The latency
  distribution is not well-characterised by its second moment, and the
  new threshold construction does not use `s`.

### Added

- `inst/cases/latency_threshold_bootstrap.json` — informational
  reference data comparing the binomial order-statistic bound against a
  10,000-replicate percentile bootstrap on representative lognormal
  baselines. Not part of the conformance contract; provided so
  consumers can verify the §12.4.4 table in `STATISTICAL-COMPANION.md`
  without an R installation.
- `scripts/bootstrap_compare.R` — the script that generates the
  bootstrap comparison fixture.

### Notes

- A local `v0.4.0` tag existed on the commit that bumped `DESCRIPTION`
  to 0.4.0 but was never pushed to `origin`, so no 0.4.0 release was
  ever published. The 0.4.0 version number is skipped to avoid
  confusion with that un-released state. Downstream consumers
  upgrading should read this as 0.3.0 → 0.5.0 directly.

## [0.3.0] — 2026-03-28

Reference data upgraded to full-precision numerical output.

## [0.2.0] — 2026-03-28

JSON Schema for conformance case files added under `schema/`.

## [0.1.0] — 2026-03-28

Initial public release.
