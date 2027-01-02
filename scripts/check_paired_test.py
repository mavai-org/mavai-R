"""Validate portable paired TEST summaries in the source tree or extracted asset."""
import json
import math
import sys
from pathlib import Path

from jsonschema import Draft202012Validator

root = Path(__file__).resolve().parents[1]
source = (root / "schema").is_dir()
schema_dir = root / "schema" if source else root
fixture_dir = (root / "inst/interchange" if source else root) / "paired-test"
schema = json.loads((schema_dir / "mavai-paired-test-1.schema.json").read_text())
Draft202012Validator.check_schema(schema)
validator = Draft202012Validator(schema)
def validate_record(record):
    validator.validate(record)
    row = record["summary"]
    if record["reference"] == record["candidate"]:
        raise ValueError("The labelled arms must differ")
    if (row["attempted"] > row["planned"]
        or row["eligible"] + row["unknown_eligibility"] > row["attempted"]
        or sum(row[key] for key in "abcd") + row["unresolved"] != row["eligible"]
        or row["reference_pass"] != row["a"] + row["b"]
        or row["candidate_pass"] != row["a"] + row["c"]
        or row["discordant"] != row["b"] + row["c"]):
        raise ValueError("Inconsistent paired populations")
    if row["status"] == "complete":
        if (row["attempted"] != row["planned"] or row["eligible"] == 0
            or row["unresolved"] or row["unknown_eligibility"]
            or not -1 <= row["lower"] <= row["estimate"] <= row["upper"] <= 1
            or row["log_p_value"] > 0
            or row["p_value"] is not None and not 0 < row["p_value"] <= 1):
            raise ValueError("Invalid complete paired result")
    if record["primaryCriterion"] in record.get("secondaryCounts", {}):
        raise ValueError("The primary criterion cannot be a secondary")


examples = {p.stem: json.loads(p.read_text()) for p in fixture_dir.glob("*.json")}
if len(examples) != 20:
    raise ValueError("Incomplete paired TEST example inventory")
for record in examples.values():
    validate_record(record)
if source:
    cases = json.loads((root / "inst/cases/paired_mcnemar.json").read_text())["cases"]
    for case in cases:
        actual = examples[case["name"]]["summary"]
        expected = case["expected"]
        assert actual.keys() == expected.keys(), case["name"]
        for key, value in expected.items():
            # CI regenerates the oracle on its own platform before this check.
            if key in {"estimate", "lower", "upper", "p_value", "log_p_value"} and value is not None:
                assert actual[key] is not None and math.isclose(
                    actual[key], value, rel_tol=1e-12, abs_tol=1e-15
                ), (case["name"], key, actual[key], value)
            else:
                assert actual[key] == value, (case["name"], key, actual[key], value)
for name, overrides in [
    ("worked", {"testOutcome": "FAIL"}),
    ("unresolved_joint", {"reason": None}),
    ("partial", {"schemaVersion": "unknown"}),
]:
    if validator.is_valid({**examples[name], **overrides}):
        raise ValueError(f"Invalid paired TEST example accepted: {name}")
bad_counts = {**examples["worked"], "summary": {**examples["worked"]["summary"], "a": 944}}
try:
    validate_record(bad_counts)
except ValueError:
    pass
else:
    raise ValueError("Accepted contradictory paired cells and marginals")
print("Validated 20 paired TEST examples and negative controls")
for name in sys.argv[1:]:
    validate_record(json.loads(Path(name).read_text()))
    print(f"Validated {name}")
