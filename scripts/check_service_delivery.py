"""Validate final service-delivery coverage offline with libxml2."""
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "inst/interchange" if (ROOT / "inst/interchange").is_dir() else ROOT
SCHEMAS = ROOT / "schema" if (ROOT / "schema").is_dir() else ROOT


def check(data, version, valid):
    result = subprocess.run(
        ["xmllint", "--nonet", "--noout", "--schema", SCHEMAS / f"verdict-{version}.xsd", "-"],
        input=data, text=True, capture_output=True,
    )
    if (result.returncode == 0) != valid:
        raise AssertionError(result.stderr)


if __name__ == "__main__":
    for version, fixture in [("1.12", "judge-defect"), ("1.15", "museum-choice"),
                             ("1.16", "zero"), ("1.16", "mixed")]:
        check((FIXTURES / f"verdict-{version}-{fixture}.xml").read_text(), version, True)
    mixed = (FIXTURES / "verdict-1.16-mixed.xml").read_text()
    for token in ("unreachable", "peer-timeout", "rate-limited", "unusable-response"):
        check(mixed.replace("server-error", token), "1.16", True)
    for old, new in [('cause="server-error"', 'cause="client-deadline"'),
                     ('cause="server-error"', 'cause="unknown"'),
                     ('cause="client-deadline" count="2"', 'cause="client-deadline" count="0"'),
                     ('cause="client-deadline" count="2"', 'cause="client-deadline" count="-1"'),
                     ('version="1.16"', 'version="1.15"')]:
        assert old in mixed
        check(mixed.replace(old, new), "1.16", False)
    zero = (FIXTURES / "verdict-1.16-zero.xml").read_text()
    check(zero.replace("<service-delivery/>", ""), "1.16", False)
    check(mixed, "1.15", False)
    print("Historical, zero and mixed records passed; seven invalid combinations rejected.")
