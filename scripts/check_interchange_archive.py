"""Test the packaged artefact from a fresh extraction and unrelated working directory."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile
import zipfile

archive = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as scratch:
    tmp = Path(scratch)
    extracted = tmp / "asset"
    with zipfile.ZipFile(archive) as zipped:
        members = zipped.namelist()
        if len(set(members)) != len(members) or zipped.testzip() is not None:
            raise ValueError("Duplicate or damaged ZIP member")
        required = {"judge-bindings/README.md", "judge-bindings/requirements.txt",
                    "mavai-baseline-1.schema.json", "mavai-baseline-2.schema.json"}
        if required.difference(members):
            raise ValueError(f"Missing ZIP members: {sorted(required.difference(members))}")
        # Check the shipped inputs against the release tree before isolating the consumers.
        root = Path(__file__).resolve().parents[1]
        fixtures = root / "inst/interchange/judge-bindings"
        sources = {p.relative_to(fixtures.parent).as_posix(): p
                   for p in fixtures.rglob("*") if p.is_file()}
        paired = root / "inst/interchange/paired-test"
        sources.update({p.relative_to(paired.parent).as_posix(): p for p in paired.glob("*.json")})
        sources["scripts/check_paired_test.py"] = root / "scripts/check_paired_test.py"
        for name in ("replay.py", "check_invariants.py", "validate_record.py"):
            rel = f"scripts/judge_bindings/{name}"
            sources[rel] = root / rel
        for name in ("mavai-baseline-1.schema.json", "mavai-baseline-2.schema.json",
                     "mavai-paired-test-1.schema.json"):
            sources[name] = root / "schema" / name
        for member, source in sources.items():
            if member not in members or zipped.read(member) != source.read_bytes():
                raise ValueError(f"Missing or stale ZIP member: {member}")
        zipped.extractall(extracted)
    subprocess.run([sys.executable, "-I", "-B", extracted / "scripts/check_service_delivery.py"],
                   cwd=tmp, check=True)
    subprocess.run([sys.executable, "-I", "-B", extracted / "scripts/check_paired_test.py"],
                   cwd=tmp, check=True)
    for script in ("replay.py", "check_invariants.py"):
        # -I also drops the script directory. Supply only the extracted oracle for local imports.
        entry = extracted / "scripts/judge_bindings" / script
        subprocess.run([sys.executable, "-I", "-B", "-c",
                        "import runpy,sys; from pathlib import Path; "
                        "p=Path(sys.argv[1]); sys.path.insert(0,str(p.parent)); "
                        "runpy.run_path(str(p),run_name='__main__')", str(entry)],
                       cwd=tmp, env={**os.environ, "HOME": str(tmp)}, check=True)
print(f"Isolated ZIP replay passed: {archive.name}")
