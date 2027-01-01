# Check-to-judge binding conformance records

The YAML records exercise the family baseline v2 envelope. The schema is mavai-baseline-2.schema.json. The selection cases name their input records in directory order and state the selected baseline and its independent expectedSamples count, or the expected refusal diagnostics. A rejected candidate contributes zero samples. The declaration cases exercise slot ordering, instrument and optionality uniformity, skipped checks and eligibility before dispatch.

From the repository root run `Rscript --vanilla scripts/validate_interchange.R`. For a focused offline replay with PyYAML and jsonschema installed, run `python3 -B scripts/judge_bindings/replay.py` and `python3 -B scripts/judge_bindings/check_invariants.py`. The oracle constructs malformed and mixed directories in temporary storage and checks the complete positive records against the v2 schema. The baseline v1 schema and its worked examples remain available for historical records.

## Replay from the interchange ZIP

Extract the entire ZIP into an empty directory. From its root, use Python 3.10 or newer with the dependencies listed in `judge-bindings/requirements.txt` (CI uses Python 3.12). If provisioning offline, use a local wheelhouse containing those packages and their dependencies:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install --no-index --find-links /path/to/wheelhouse -r judge-bindings/requirements.txt
.venv/bin/python -B scripts/judge_bindings/replay.py
.venv/bin/python -B scripts/judge_bindings/check_invariants.py
```

An already provisioned interpreter can run the last two commands directly. Keep assertions enabled. The ZIP contains the schema at its root, the source records, museum measurement, selection and declaration cases under judge-bindings, and the Python generators for every mutated, malformed and mixed candidate in the three scripts. Both checks run offline using temporary directories. No repository checkout, model, R installation or generated file from a previous run is required.
