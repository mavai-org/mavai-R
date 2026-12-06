# Judgements: the answer, the request and the stock instructions of a judge

Canonical artefacts for the `language-model-judge` service type of `mavai-services/1`. Like `inst/formats/`, this directory is publication only: the prose specification is canonical in the mavai family's internal requirements catalog, nothing here is computed in R, and no statistical authority is claimed.

| File | What it is |
|---|---|
| `mavai-judgement-1.schema.json` | The answer every judge gives: `reasoning`, then `verdict`, one of `pass`, `fail`, `cannot-judge`. |
| `request/fixed-text-1.txt` | The fixed explanatory text that opens the user message of every judge request. Layout version 1. |
| `request/golden-requests-1.json` | Golden requests: for given input, response and rubric, the user message a reader must send. |
| `request/templated-requests-1.json` | Conformance cases for a judge's own request template: a template with its input, response and rubric, and the user message a reader must send, byte for byte; and templates a reader must refuse. |
| `stock.yaml` | The stock instructions, each with its file and its statement on the rubric (`required` or `none`). |
| `stock/*.md` | The stock instructions' texts. A reader ships them byte-identical. |
| `fingerprints-1.json` | Conformance cases for a judge's configuration fingerprint: a resolved configuration, its canonical text and the fingerprint a reader must compute. |

## The request

A judge request is the judge's `system-prompt` as the system message, unchanged, then one user message: the fixed text, a blank line, and one JSON object with the keys `input`, `response` and, only when the contract declares one for that input, `rubric`. Every value is a string; a value that is not plain text is given as its JSON text inside the string. The golden requests state what is binding (the fixed text exactly, the keys and their order, the string values, the absence of `rubric`) and what is not (whitespace, the escaping of non-ASCII characters).

The layout's version (1) and the judgement schema's version (1) are part of a judge's configuration fingerprint. A change to the fixed text or to the object's shape is a new layout version.

## The fingerprint

**A request template replaces the default layout.** A judge that declares `request-template` is sent the template as its whole user message, with `{{input}}`, `{{response}}` and `{{rubric}}` replaced; the fixed text and the JSON object are not sent. `R/judge_request_template.R` is the oracle: `judge_request_render` renders a template and `judge_request_template_refusal` says why one is refused. The template's text is a member of the fingerprint, in place of the default layout's version.

A judge's fingerprint is the first 12 hexadecimal characters of the SHA-256 digest of its content-determining configuration, written as one JSON object by RFC 8785 and encoded as UTF-8. Every reader computes the same value for the same judge, so a verdict's judge can be matched with the judge's own records whichever framework wrote them. `fingerprints-1.json` gives the cases. `retry`, `pacing` and `budget` are never members: they change how many judgements arrive, not what a judgement says.

## The stock instructions

Release 1 carries three: `judge/equivalent@1` (requires a rubric), `judge/answers-the-question@1` and `judge/refused@1` (take none). Their texts were written here to the meanings the catalog states case by case. No text was copied from another tool.

**A stock instruction is a starting point.** These texts had not been run against a real model when they were released, and they carry no claim of accuracy for any domain. An author who depends on a judgement writes the judge's instruction for their own case and measures it, with a contract whose service under test is the judge.

A published identifier's text never changes. An improved text is published as a new version (`@2`), beside the old one.
