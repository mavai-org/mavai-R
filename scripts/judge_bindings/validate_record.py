"""Offline fixture validation for maintainer review. No discovery or runtime entry point."""
from hashlib import sha256
import json
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[2]
if (ROOT / "judge-bindings").is_dir():
    HERE = ROOT / "judge-bindings"
    schema_dir = ROOT
else:
    HERE = ROOT / "inst/interchange/judge-bindings"
    schema_dir = ROOT / "schema"
SCHEMA = json.loads((schema_dir / "mavai-baseline-2.schema.json").read_text())
Draft202012Validator.check_schema(SCHEMA)
VALIDATOR = Draft202012Validator(SCHEMA)


class UniqueLoader(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        keys = [self.construct_object(k, deep=deep) for k, _ in node.value]
        if any(not isinstance(k, str) for k in keys) or len(set(keys)) != len(keys):
            raise ValueError("invalid-mapping")
        return super().construct_mapping(node, deep=deep)


def envelope_version(doc):
    if not isinstance(doc, dict) or not isinstance(doc.get("schemaVersion"), str):
        raise ValueError("invalid-record")
    return doc["schemaVersion"]


def read_record(raw):
    doc = yaml.load(raw, Loader=UniqueLoader)
    if envelope_version(doc) != "mavai-baseline-2":
        raise ValueError("unsupported-envelope")
    block = doc.get("judgeBindings")
    if isinstance(block, dict) and "version" in block and block["version"] != "check-judge/1":
        raise ValueError("unsupported-component")
    if not VALIDATOR.is_valid(doc):
        raise ValueError("invalid-record")
    lines = raw.splitlines(keepends=True)
    # Family integrity covers the original bytes except the fingerprint line.
    if sum(line.startswith(b"contentFingerprint:") for line in lines) != 1 or doc["contentFingerprint"] != (
        "sha256:" + sha256(b"".join(line for line in lines if not line.startswith(b"contentFingerprint:"))).hexdigest()
    ):
        raise ValueError("integrity")
    if "sites" not in block:
        return doc  # Descriptive only. There is no asserted complete site list.
    sites = block["sites"]
    keys = [(r["criterion"], r["slot"]) for r in sites]
    if keys != sorted(set(keys)) or any(c not in doc["criteria"] for c, _ in keys):
        raise ValueError("invalid-site")
    by_site = dict(zip(keys, sites))
    profile = {k: v for k, v in doc["covariateProfile"].items() if k.startswith("judge:")}
    if profile != {"judge:" + r["judge"]: r["fingerprint"] for r in sites} or any(
        profile["judge:" + r["judge"]] != r["fingerprint"] for r in sites
    ):
        raise ValueError("instrument-conflict")
    for criterion, result in doc["criteria"].items():
        for group in result.get("judgeEvidence", []):
            site = by_site.get((criterion, group["checkIndex"]))
            if not site or any(site[k] != group[k] for k in ("judge", "fingerprint")):
                raise ValueError("evidence-conflict")
    return doc
