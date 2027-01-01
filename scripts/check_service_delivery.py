"""Validate final service-delivery coverage offline with libxml2."""
from pathlib import Path
import subprocess
import sys
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "inst/interchange" if (ROOT / "inst/interchange").is_dir() else ROOT
SCHEMAS = ROOT / "schema" if (ROOT / "schema").is_dir() else ROOT


def valid_totals(data):
    """Run after XSD validation; each affected trial can contribute just once."""
    root = ElementTree.fromstring(data)
    limit = 2**64 - 1
    for row in root.findall(".//{*}per-criterion/{*}criterion"):
        block = row.find("{*}service-delivery")
        if block is None:
            continue
        budget = int(row.attrib["fail"]) + int(row.get("undecided", "0"))
        if int(row.attrib["fail"]) < 0 or budget > limit:
            return False
        if sum(int(entry.attrib["count"]) for entry in block) > budget:
            return False
    return True


def check(data, version, valid):
    result = subprocess.run(
        ["xmllint", "--nonet", "--noout", "--schema", SCHEMAS / f"verdict-{version}.xsd", "-"],
        input=data, text=True, capture_output=True,
    )
    accepted = result.returncode == 0 and valid_totals(data)
    if accepted != valid:
        if result.returncode == 0 and not accepted:
            raise ValueError("service-delivery counts exceed the supported failed and undecided population")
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
    for count, expected in [("5", True), ("6", False), ("18446744073709551616", False),
                            ("1.5", False), ("+02", True)]:
        needle = 'cause="client-deadline" count="2"'
        check(mixed.replace(needle, f'cause="client-deadline" count="{count}"', 1), "1.16", expected)
    check(mixed.replace('undecided="2"', 'undecided="18446744073709551615"', 1), "1.16", False)
    for filename in sys.argv[1:]:
        data = Path(filename).read_text()
        check(data, ElementTree.fromstring(data).attrib["version"], True)
    print("Verdict service coverage schema and population checks passed.")
