"""Replay the System One judge role with the same normaliser as an ordinary choice service."""
from collections import Counter
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
from xml.etree import ElementTree

from check_decision_choice import InvalidDelivery, normalise, parse, request

ROOT = Path(__file__).resolve().parents[1]
CASES = ROOT / "inst/formats/corpus/decision-judge"
RECORDS = ROOT / "inst/interchange"


def read(name):
    return parse((CASES / name).read_text())


def encode(obj, *, sort=False):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"), sort_keys=sort)


def state(exchange):
    return encode({k: exchange[k] for k in ("input", "response", "rubric") if k in exchange})


def evidence(answer):
    if answer["status"] == "selected":
        label = answer["label"]
        return {"kind": "choice", "outcome": "undecided" if label == "cannot-judge" else label,
                "cause": "selected", "label": label, "probability": answer["probabilities"][label]}
    return {"kind": "choice", "outcome": "undecided", "cause": answer["status"]}


def check_wire(config):
    labels = config["questions"]["agreement"]["labels"]
    for row in read("answers.json"):
        try:
            if "canonical" in row:
                answer = row["canonical"]
            else:
                answer = normalise(parse(row["wire"]), "agreement", labels)["answers"]["agreement"]
            result = evidence(answer)
        except InvalidDelivery:
            result = {"kind": "choice", "cause": "unusable-response", "outcome": "undecided"}
        expected = row["evidence"] if "evidence" in row else parse(row["evidenceJson"])
        assert result == expected, row["id"]
    for row in read("requests.json"):
        actual = state(row["exchange"])
        assert actual == row["state"]
        assert sha256(actual.encode()).hexdigest() == row["stateSha256"]
        packet = request(config, actual)
        assert packet == row["request"]
        assert sha256(encode(packet).encode()).hexdigest() == row["requestSha256"]
    contract = read("contract.json")
    qualification = read("qualification.json")
    for subject, exchange in zip(contract["inputs"], qualification["inputs"], strict=True):
        binding = contract["criteria"][0]["rubric"]["from-input"]
        material = {"input": subject["input"], "response": exchange["response"],
                    "rubric": subject["values"][binding]}
        assert state(material) == state(exchange)
        assert state(material) in [row["state"] for row in read("requests.json")]
        assert "gold" not in parse(state(exchange))


def delivery(row):
    if not row["events"]:
        return "skipped", 0
    for count, event in enumerate(row["events"][:row["attempts"]], 1):
        if event in (401, 403, 404) or (event == 400 and not row["prior"]):
            return "stop:judge-defect", count
        if event in (400, "invalid"):
            return "undecided:unusable-response", count
        if event == 200:
            return "pass", count
        cause = "rate-limited" if event == 429 else event
    return "undecided:" + cause, count


def check_identity():
    vectors = read("identity.json")
    reference = "18:00"
    for row in vectors["vectors"]:
        cfg = deepcopy(vectors["effective"])
        bound = reference
        key, val = row["change"], row["value"]
        if key == "instructions":
            cfg["questions"]["agreement"][key] = val
        elif key == "meaning":
            cfg["questions"]["agreement"]["labels"]["fail"] = val
        elif key == "reference":
            bound = val
        elif key in cfg:
            cfg[key] = val
        eligible = bool(cfg["deployment"] and cfg["revision"])
        canonical = encode(cfg, sort=True) if eligible else None
        digest = sha256(canonical.encode()).hexdigest()[:12] if eligible else None
        assert (canonical, digest) == (row["canonical"], row["fingerprint"]), key
        reuse = eligible and digest == vectors["vectors"][0]["fingerprint"] and bound == reference
        assert reuse == row["reuse"], key


def check_bindings():
    for row in read("bindings.json"):
        eligible = row["baselineState"] == row["currentState"] == "verified"
        dispatch = eligible and row["baselineRevision"] == row["verifiedRevision"]
        if not eligible:
            result = "unresolved"
        elif not dispatch:
            result = "remeasure"
        elif (row["returned"] != row["declared"] or
              row["returnedRevision"] not in (None, row["verifiedRevision"])):
            result = "identity-defect"
        else:
            result = "eligible"
        assert (dispatch, result) == (row["dispatch"], row["result"]), row["id"]


def assessment(entries, criterion):
    checks = []
    for entry in entries:
        rubric = entry["values"][criterion["rubric"]["from-input"]]
        check = [criterion["name"], 0, "judge", "raw", None, criterion["judge"], False, None, rubric]
        checks.append([entry["input"], [check]])
    def digest(value):
        return sha256(json.dumps(value, ensure_ascii=False).encode()).hexdigest()
    return {"inputsIdentity": digest(sorted(entry["input"] for entry in entries)),
            "assessment": digest(["mavai:assessment/1", sorted(checks)])}


def check_reports():
    rows = read("population.json")
    counts = Counter(rows["tickets"])
    assert rows["counts"] == dict(passed=counts["pass"], failed=counts["fail"], undecided=counts["tie"])
    for mode in ("baseline", "explore", "optimize"):
        raw = (RECORDS / f"{mode}-museum-choice.yaml").read_text()
        if mode == "baseline":
            # This worked YAML uses JSON flow values, one top-level field per line.
            doc = {key: parse(value) for key, value in
                   (line.split(": ", 1) for line in raw.splitlines())}
            prefix = raw.split("contentFingerprint: ", 1)[0].encode()
            contract = read("contract.json")
            entries = contract["inputs"]
            measure = assessment(entries, contract["criteria"][0])
            assert measure == read("assessment.json")["original"]
            assert doc["inputsIdentity"] == measure["inputsIdentity"]
            assert doc["covariateProfile"]["mavai:assessment/1"] == measure["assessment"]
            entries[0]["values"]["reference"] = "17:00"
            changed = assessment(entries, contract["criteria"][0])
            assert changed == read("assessment.json")["editedFirstReference"]
            assert changed["inputsIdentity"] == measure["inputsIdentity"]
            assert changed["assessment"] != measure["assessment"]
            assert doc["contentFingerprint"] == "sha256:" + sha256(prefix).hexdigest()
        else:
            doc = parse(raw)
        if mode == "optimize":
            doc = doc["iterations"][0]
        criteria = doc["criteria"] if mode == "baseline" else doc["statistics"]["criteria"]
        row = criteria["agrees"]
        if mode == "baseline":
            assert row["trials"] == len(rows["tickets"]) and row["successes"] == counts["pass"]
        else:
            assert (row["pass"], row["fail"]) == (counts["pass"], counts["fail"])
        assert row["undecided"] == counts["tie"]
        group, = row["judgeEvidence"]
        assert group["counts"] == dict(counts) and group["total"] == sum(group["counts"].values())
        assert len(group["examples"]) == 3
        for sample, ticket in zip(group["examples"], rows["tickets"]):
            item = sample["evidence"]
            assert item.get("label", item["cause"]) == ticket
        assert doc["cost"]["totalTokens"] == 0 and doc["cost"]["tokens"][1]["input"] == 220
    judge = ElementTree.parse(RECORDS / "verdict-1.15-museum-choice.xml").find(".//{*}judge")
    assert [int(judge.get(k)) for k in ("passed", "failed", "cannot-judge")] == [8, 1, 1]
    assert {e.get("cause"): int(e.get("trials")) for e in judge.findall("{*}choice-check/{*}count")} == dict(counts)
    examples = judge.findall("{*}choice-check/{*}example")
    assert [el[0].get("label", el[0].text) for el in examples] == rows["tickets"][:3]


if __name__ == "__main__":
    check_wire(read("services.json")["services"]["reference-checker"]["configuration"])
    check_identity()
    check_bindings()
    for case in read("delivery.json"):
        assert delivery(case) == (case["expected"], case["calls"]), case["id"]
    check_reports()
    print("ok    exact decision-judge wire, identity, delivery and four-mode evidence replay")
