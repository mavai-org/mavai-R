"""Drive the interchange oracle from published JSON vectors and verified baseline bytes."""

import copy
import json
import sys
from pathlib import Path

from check_decision_comparison import compare, fingerprint, identity

DATA = Path("inst/interchange/decision-comparison")
SIDES = ("incumbent", "candidate")


def unique(pairs):
    fields = {}
    for key, value in pairs:
        if key in fields:
            raise ValueError("duplicate JSON key: " + key)
        fields[key] = value
    return fields


def load(path):
    return json.loads(path.read_bytes(), object_pairs_hook=unique)


def pretty(value):
    return (json.dumps(value, indent=2) + "\n").encode()


def verify_baseline(raw, doc):
    body, marker, trailer = raw.rpartition(b"\ncontentFingerprint: ")
    if (not marker or json.loads(trailer) != doc["contentFingerprint"]
            or fingerprint(body + b"\n") != doc["contentFingerprint"]):
        raise ValueError("baseline integrity")


def frozen(cohort, parsed):
    directory = DATA / cohort
    state = {"manifest": load(directory / "manifest.json")}
    for side in SIDES:
        baseline = load(parsed / (cohort + "-" + side + ".json"))
        raw = (directory / (side + "-baseline.yaml")).read_bytes()
        verify_baseline(raw, baseline)
        try:
            verify_baseline(raw.replace(b"ticket-router", b"other-router", 1), baseline)
        except ValueError:
            pass
        else:
            raise AssertionError("modified baseline accepted")
        state[side + "Baseline"] = baseline
        state[side + "Evidence"] = load(directory / (side + "-evidence.json"))
    return state


def apply_change(state, change):
    parts = change["path"].split("/")
    # Colons and slashes are legal in covariate names. Only paths under
    # covariateProfile consume the remainder as a literal key.
    if "covariateProfile" in parts:
        i = parts.index("covariateProfile") + 1
        parts[i:] = ["/".join(parts[i:])]
    parent = state
    for part in parts[:-1]:
        parent = parent[int(part) if isinstance(parent, list) else part]
    key = int(parts[-1]) if isinstance(parent, list) else parts[-1]
    if change.get("reverse"):
        parent[key].reverse()
    elif change.get("remove"):
        del parent[key]
    else:
        parent[key] = change["value"]


def capture(state, original, cohort):
    sources = {}
    for key, value in state.items():
        if key.endswith("Baseline"):
            sources[key] = value["contentFingerprint"]
        elif value is None:
            sources[key] = None
        else:
            file = "manifest.json" if key == "manifest" else key[:-8] + "-evidence.json"
            raw = (DATA / cohort / file).read_bytes() if value == original[key] else pretty(value)
            sources[key] = fingerprint(raw)
    return sources


def run_case(state, original, cohort):
    baselines = {s: state[s + "Baseline"] for s in SIDES}
    evidence = {s: state[s + "Evidence"] for s in SIDES}
    # A change to baseline data in a labelled variant represents a different
    # valid measurement. Re-seal it, and link its sidecar to that measurement.
    for side, baseline in baselines.items():
        if baseline != original[side + "Baseline"]:
            body = "".join(k + ": " + json.dumps(v) + "\n" for k, v in baseline.items()
                           if k != "contentFingerprint").encode()
            seal = fingerprint(body)
            baseline["contentFingerprint"] = seal
            if evidence[side] is not None:
                evidence[side]["baseline"] = seal
    return compare(state["manifest"], baselines, evidence, capture(state, original, cohort))


def expect_subset(actual, expected):
    for key, value in expected.items():
        if isinstance(value, dict):
            expect_subset(actual[key], value)
        else:
            assert actual[key] == value, (key, actual[key], value)


def check_corpus(directory, manifest):
    labelled = load(directory / "labelled-source.json")
    ids = [row["id"] for row in labelled]
    assert sorted(ids) == sorted(manifest["design"]["occurrences"])
    identity_record = manifest["identity"]
    def digest(value):
        return fingerprint(json.dumps(value, ensure_ascii=False).encode())[7:]
    assert digest(sorted(row["input"] for row in labelled)) == identity_record["inputsIdentity"]
    slots = sorted([r["id"], r["input"], r["gold"]] for r in labelled)
    assert digest(slots) == manifest["design"]["corpusRevision"]
    rows = []
    for r in labelled:
        checks = [[manifest["criterion"], i, "equals", "decision", "$.answers.route." + key,
                   None, False, None, operand] for i, (key, operand) in
                  enumerate([("status", "selected"), ("label", r["gold"])])]
        rows.append([r["input"], checks])
    assert digest(["mavai:assessment/1", sorted(rows, key=json.dumps)]) == identity_record[
        "covariateProfile"]["mavai:assessment/1"]


def main(parsed):
    checks = []
    def validate(kind, value, valid=True):
        checks.append({"schema": kind, "document": json.dumps(value), "valid": valid})
    # A decision's named question contributes its exact meaning to identity.
    wire = load(Path("inst/formats/corpus/decision-choice/normalisation.json"))["request"]
    questions = {name: {"type": q["type"], "instructions": q["instructions"], "labels": q["criteria"]}
                 for name, q in wire["questions"].items()}
    question_digest = fingerprint(json.dumps(questions, sort_keys=True, ensure_ascii=False,
                                             separators=(",", ":")).encode())[7:]
    fixtures = {}
    for cohort in ("routing", "repeated"):
        original = frozen(cohort, parsed)
        fixtures[cohort] = original
        check_corpus(DATA / cohort, original["manifest"])
        assert original["manifest"]["identity"]["covariateProfile"]["questions"] == question_digest
        for key, value in original.items():
            kind = "manifest" if key == "manifest" else "baseline" if key.endswith("Baseline") else "evidence"
            validate(kind, value)
        incumbent, candidate = (original[s + "Baseline"] for s in SIDES)
        assert identity(incumbent) == identity(copy.deepcopy(incumbent))
        assert identity(incumbent) != identity(candidate)
        report = run_case(copy.deepcopy(original), original, cohort)
        assert report == load(DATA / cohort / "comparison.json"), cohort
        validate("comparison", report)
    cases = load(DATA / "cases.json")
    assert len({c["id"] for c in cases}) == len(cases)
    for case in cases:
        original = fixtures[case["cohort"]]
        state = copy.deepcopy(original)
        for change in case["changes"]:
            apply_change(state, change)
        expected = case["expected"]
        if "schemaRefusal" in expected:
            key = expected["schemaRefusal"]
            validate("manifest" if key == "manifest" else "evidence", state[key], False)
            continue
        report = run_case(state, original, case["cohort"])
        for key, value in state.items():
            if value != original[key] and value is not None:
                kind = "manifest" if key == "manifest" else "baseline" if key.endswith("Baseline") else "evidence"
                validate(kind, value)
        validate("comparison", report)
        try:
            if expected.get("matchesFrozenReport"):
                frozen_report = load(DATA / case["cohort"] / "comparison.json")
                assert {k: v for k, v in report.items() if k != "sources"} == {
                    k: v for k, v in frozen_report.items() if k != "sources"}
            else:
                expect_subset(report, expected)
        except AssertionError as exc:
            raise AssertionError(case["id"]) from exc
    (parsed / "checks.json").write_bytes(pretty(checks))
    print(f"ok    two frozen comparison reports and {len(cases)} labelled variants")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
