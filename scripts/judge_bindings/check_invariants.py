"""Semantic negatives and declaration-based eligibility, independent of trial history."""
import json

from replay import edited, records
from validate_record import HERE, read_record


def reject(raw, expected):
    try:
        read_record(raw)
    except ValueError as exc:
        assert str(exc) == expected, (exc, expected)
    else:
        raise AssertionError(f"accepted fixture expecting {expected}")


def declaration(case):
    if not case["enumerable"]:
        return "unresolved-declaration"
    occurrences = [row["criterion"] + row.get("sparse", []) for row in case["occurrences"]]
    rows = []
    for i in range(max(map(len, occurrences))):
        values = {row[i] if i < len(row) else None for row in occurrences}
        judges = values - {None, "deterministic"}
        if len(judges) > 1:
            return "heterogeneous-site"
        if judges:
            if len(values) > 1 and not case["assessmentProven"]:
                return "unproved-applicability"
            mode, name = judges.pop().split(":")
            rows.append([i, name, mode == "optional"])
    return rows


def sites(doc):
    return doc["judgeBindings"]["sites"]


bad = [
    ("java", lambda d: sites(d).append(sites(d)[0].copy()), "invalid-site"),
    ("java", lambda d: sites(d).reverse(), "invalid-site"),
    ("java", lambda d: sites(d)[0].update(criterion="absent"), "invalid-site"),
    ("java", lambda d: sites(d).clear(), "instrument-conflict"),
    ("repeat", lambda d: sites(d)[1].update(fingerprint="conflict"), "instrument-conflict"),
    ("java", lambda d: d["covariateProfile"].update({"judge:extra":"value"}), "instrument-conflict"),
    ("choice", lambda d: d["criteria"]["agrees"]["judgeEvidence"][0].update(checkIndex=1), "evidence-conflict"),
    ("java", lambda d: d.pop("judgeBindings"), "invalid-record"),
    ("java", lambda d: d["judgeBindings"].update(version="unknown"), "unsupported-component"),
]
for source, mutation, error in bad:
    reject(edited(source, mutation), error)
reject(b"serviceName: duplicate\n" + records["java"], "invalid-mapping")
reject(records["tampered"], "integrity")
cases = json.loads((HERE / "declaration-cases.json").read_text())
for case in cases:
    assert declaration(case) == case["expect"], case["name"]


def unicode_sites(doc):
    base = doc["criteria"].pop("advice")
    for row, name in zip(sites(doc), ["\ue000", "\U00010000"]):
        row["criterion"] = name
        doc["criteria"][name] = base.copy()


read_record(edited("java", unicode_sites))
print(f"Eleven invalid records rejected; scalar ordering and {len(cases)} declaration cases passed")
