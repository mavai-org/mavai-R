"""Materialise review-only candidate directories and replay their eligibility expectations."""
from hashlib import sha256
import json
from pathlib import Path
from tempfile import TemporaryDirectory

import yaml

from validate_record import HERE, UniqueLoader, envelope_version, read_record

records = {p.stem: p.read_bytes() for p in (HERE / "records").glob("*.yaml")}
records["choice"] = (HERE / "museum-choice.yaml").read_bytes()


def edited(source, change):
    doc = yaml.safe_load(records[source])
    del doc["contentFingerprint"]
    change(doc)
    body = yaml.safe_dump(doc, allow_unicode=True, sort_keys=False).encode()
    return body + b"contentFingerprint: sha256:" + sha256(body).hexdigest().encode() + b"\n"


def legacy(doc):
    doc["schemaVersion"] = "mavai-baseline-1"
    del doc["judgeBindings"]


records["legacy"] = edited("empty", legacy)
records["nativeLegacy"] = b"schemaVersion: punit-baseline-3\nuseCaseId: advice\ncovariates: {}\n"
records["unknown"] = edited("file", lambda d: d.update(schemaVersion="future"))
records["tampered"] = records["java"].replace(b"2027-01-01", b"2027-01-02")
records["descriptive"] = edited("java", lambda d: d.update(judgeBindings={
    "version": "check-judge/1", "ineligibleReason": "heterogeneous-site"}))
records["differentAssessment"] = edited("choice", lambda d: d["covariateProfile"].update(
    {"mavai:assessment/1": "7ad5f3f7569c647f71b3d638b4c633949b517c84dfcada607f774f29a508e13b"}))
records["differentRevision"] = edited("choice", lambda d: d["decisionJudgeIdentity"]["reference-checker"].update(revision="sha256:" + "b" * 64))
records["unresolved"] = edited("choice", lambda d: d["decisionJudgeIdentity"].update({"reference-checker": {"state": "unresolved"}}))
records["operational"] = edited("choice", lambda d: d.update(factorRecord={"judge:reference-checker:pacing-ms": "1"}))


records["brokenHint"] = b"serviceContractId: ["
records["unrelatedBroken"] = b"not: ["
records["unrelatedFuture"] = edited("file", lambda d: d.update(schemaVersion="future", serviceContractId="elsewhere"))


def measured_samples(doc, count, lower_bound):
    doc["execution"].update(samplesExecuted=count, samplesPlanned=count)
    doc["criteria"]["advice"].update(trials=count, successes=count, wilsonLowerBound=lower_bound)


records["largeSwap"] = edited("javaSwap", lambda d: measured_samples(d, 1000, 0.9962))
records["largeCompatible"] = edited("java", lambda d: measured_samples(d, 1000, 0.9962))
records["smallCompatible"] = edited("java", lambda d: measured_samples(d, 1, 0.2699))
records["listVersion"] = edited("java", lambda d: d.update(schemaVersion=[]))
records["mapVersion"] = edited("java", lambda d: d.update(schemaVersion={}))


def relevant(raw, name, current, case):
    # File-name hints belong to the directory fixture, independent of parse success.
    if name == case.get("hint"):
        return True
    try:
        header = yaml.load(raw, Loader=UniqueLoader)
    except (ValueError, yaml.YAMLError):
        return False
    return isinstance(header, dict) and header.get("serviceContractId", header.get("useCaseId")) == current["serviceContractId"]


def eligible(raw, current):
    try:
        header = yaml.load(raw, Loader=UniqueLoader)
    except yaml.YAMLError as exc:
        raise ValueError("invalid-yaml") from exc
    if envelope_version(header) in {"punit-baseline-3", "mavai-baseline-1"}:
        raise ValueError("remeasure")  # No independent legacy proof in these cases.
    doc = read_record(raw)
    if "sites" not in doc["judgeBindings"]:
        raise ValueError("descriptive-only")
    if any(doc[key] != current[key] for key in ("serviceName", "serviceContractId", "inputsIdentity")):
        raise ValueError("identity-mismatch")
    if doc["judgeBindings"] != current["judgeBindings"]:
        raise ValueError("binding-mismatch")
    if doc["covariateProfile"] != current["covariateProfile"]:
        raise ValueError("assessment-mismatch")
    stored = doc.get("decisionJudgeIdentity", {})
    active = current.get("decisionJudgeIdentity", {})
    if any(r["state"] != "verified" for r in [*stored.values(), *active.values()]):
        raise ValueError("unresolved")
    if stored != active:
        raise ValueError("revision-mismatch")
    return doc


def replay(case):
    current = read_record(records[case["current"]])
    errors = []
    contributions = {}
    with TemporaryDirectory() as tmp:
        directory = Path(tmp)
        for i, name in enumerate(case["candidates"]):
            (directory / f"{i}-{name}.yaml").write_bytes(records[name])
        for candidate in sorted(directory.iterdir()):
            raw = candidate.read_bytes()
            name = candidate.stem.split("-", 1)[1]
            try:
                doc = eligible(raw, current)
            except ValueError as err:
                if case.get("explicit") or relevant(raw, name, current, case):
                    errors.append(str(err))
                if case.get("explicit"):
                    break
                continue
            selected = name
            contributions[selected] = doc["execution"]["samplesExecuted"]
            break
    if "select" in case:
        assert contributions == {case["select"]: case["expectedSamples"]}, (case, contributions)
        if "errors" in case:
            assert errors == case["errors"], (case, errors)
    else:
        assert not contributions and errors == case["errors"], (case, errors)


if __name__ == "__main__":
    for raw in [*(p.read_bytes() for p in (HERE / "records").glob("*.yaml")), records["choice"]]:
        read_record(raw)
    cases = json.loads((HERE / "selection.json").read_text())
    for case in cases:
        replay(case)
    print(f"Eight complete positive records and {len(cases)} directory selection cases passed")
