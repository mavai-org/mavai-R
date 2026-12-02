# Judgements: the answer, the request and the stock instructions of a judge

Canonical artefacts for the `language-model-judge` service type of `mavai-services/1`. Like `inst/formats/`, this directory is publication only: the prose specification is canonical in the mavai family's internal requirements catalog, nothing here is computed in R, and no statistical authority is claimed.

| File | What it is |
|---|---|
| `mavai-judgement-1.schema.json` | The answer every judge gives: `reasoning`, then `verdict`, one of `pass`, `fail`, `cannot-judge`. |
| `request/fixed-text-1.txt` | The fixed explanatory text that opens the user message of every judge request. Layout version 1. |
| `request/golden-requests-1.json` | Golden requests: for given input, response and rubric, the user message a reader must send. |
| `stock.yaml` | The stock instructions, each with its file and its statement on the rubric (`required` or `none`). |
| `stock/*.md` | The stock instructions' texts. A reader ships them byte-identical. |

## The request

A judge request is the judge's `system-prompt` as the system message, unchanged, then one user message: the fixed text, a blank line, and one JSON object with the keys `input`, `response` and, only when the contract declares one for that input, `rubric`. Every value is a string; a value that is not plain text is given as its JSON text inside the string. The golden requests state what is binding (the fixed text exactly, the keys and their order, the string values, the absence of `rubric`) and what is not (whitespace, the escaping of non-ASCII characters).

The layout's version (1) and the judgement schema's version (1) are part of a judge's configuration fingerprint. A change to the fixed text or to the object's shape is a new layout version.

## The stock instructions

Release 1 carries three: `judge/equivalent@1` (requires a rubric), `judge/answers-the-question@1` and `judge/refused@1` (take none). Their texts were written here to the meanings the catalog states case by case. No text was copied from another tool.

**A stock instruction is a starting point.** These texts had not been run against a real model when they were released, and they carry no claim of accuracy for any domain. An author who depends on a judgement writes the judge's instruction for their own case and measures it, with a contract whose service under test is the judge.

A published identifier's text never changes. An improved text is published as a new version (`@2`), beside the old one.
