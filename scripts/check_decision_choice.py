"""Replay the published decision-choice fixtures locally, using exact JSON decimals."""

import json
import sys
from decimal import Decimal
from fractions import Fraction
from pathlib import Path

FIXTURES = Path(__file__).resolve().parents[1] / "inst/formats/corpus/decision-choice"


class InvalidDelivery(ValueError):
    """A wire payload that cannot produce a canonical decision."""


def unique_members(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise InvalidDelivery("duplicate-key")
        result[key] = value
    return result


def nonfinite(_):
    raise InvalidDelivery("nonfinite")


def parse(raw):
    try:
        return json.loads(raw, object_pairs_hook=unique_members, parse_float=Decimal,
                          parse_constant=nonfinite)
    except json.JSONDecodeError as exc:
        raise InvalidDelivery("malformed-json") from exc


def probability(value):
    return type(value) in (int, Decimal) and 0 <= value <= 1


def normalise(body, name, labels):
    if not isinstance(body, dict) or not isinstance(body.get("model"), str) or not body["model"]:
        raise InvalidDelivery("envelope")
    usage = body.get("usage")
    if not isinstance(usage, dict) or any(type(usage.get(key)) is not int or usage[key] < 0
                                          for key in ("input_tokens", "output_tokens")):
        raise InvalidDelivery("usage")
    answers = body.get("answers")
    if not isinstance(answers, dict) or set(answers) != {name}:
        raise InvalidDelivery("answers")
    answer = answers[name]
    if not isinstance(answer, dict) or answer.get("type") != "choice":
        raise InvalidDelivery("answer-type")
    if not probability(answer.get("confidence")):
        raise InvalidDelivery("confidence")
    scores = answer.get("probabilities")
    if not isinstance(scores, dict) or scores.keys() != labels.keys():
        raise InvalidDelivery("labels")
    if not all(probability(value) for value in scores.values()):
        raise InvalidDelivery("probability")
    # Fraction preserves every supplied digit when adding, even beyond Decimal's
    # default arithmetic precision. The tolerance applies only to this sum.
    if abs(sum(map(Fraction, scores.values())) - 1) > Fraction(1, 1000000):
        raise InvalidDelivery("total")
    maximum = max(scores.values())
    winners = [key for key, value in scores.items() if value == maximum]
    if answer.get("choice") not in winners:
        raise InvalidDelivery("winner")
    selected = len(winners) == 1
    return {"answers": {name: {"status": "selected" if selected else "tie",
                               "label": winners[0] if selected else None,
                               "probabilities": scores}}}


def request(config, ticket):
    name, question = next(iter(config["questions"].items()))
    return {"model": config["model"], "state": ticket, "questions": {name: {
        "type": question["type"], "instructions": question["instructions"],
        "criteria": question["labels"]}}}


def verify_cases(vectors, name, labels):
    for case in vectors["cases"]:
        try:
            if case.get("event") == "explicit-abstention":
                # Adapter-level signal. The System One choice wire profile
                # defines no refusal body; a missing answer is a delivery error.
                result = {"answers": {name: {"status": "abstained", "label": None,
                                             "probabilities": None}}}
            else:
                result = normalise(parse(case["responseJson"]), name, labels)
        except InvalidDelivery as exc:
            assert case.get("error") == str(exc), case["id"]
        else:
            assert "error" not in case and result == parse(case["canonicalJson"]), case["id"]


def replay(rows, configs, name, reverse):
    categories = {(True, True): "both", (True, False): "incumbentOnly",
                  (False, True): "candidateOnly", (False, False): "neither"}
    counts = dict.fromkeys(categories.values(), 0)
    for row in rows:
        correct = []
        for side, config in configs.items():
            expected = row[side]
            if reverse:
                question = config["questions"][name]
                reordered = dict(reversed(question["labels"].items()))
                config = {**config, "questions": {name: {**question, "labels": reordered}}}
            packet = request(config, row["input"])
            assert packet == expected["request"], (row["input"], side)
            labels = packet["questions"][name]["criteria"]
            body = expected["response"]
            if reverse:
                answer = body["answers"][name]
                body = {**body, "answers": {name: {**answer, "probabilities":
                        dict(reversed(answer["probabilities"].items()))}}}
            result = normalise(body, name, labels)
            assert result == expected["canonical"], (row["input"], side)
            decision = result["answers"][name]
            passed = decision["status"] == "selected" and decision["label"] == row["gold"]
            assert passed is expected["correct"], (row["input"], side)
            correct.append(passed)
        counts[categories[tuple(correct)]] += 1
    return counts


def main(service_path):
    service = parse(Path(service_path).read_text())["services"]["ticket-router"]
    base = service["configuration"]
    configs = {"incumbent": base, "candidate": {**base, **service["explorations"][0]}}
    name, question = next(iter(base["questions"].items()))
    vectors = parse((FIXTURES / "normalisation.json").read_text())
    corpus = parse((FIXTURES / "routing.json").read_text())
    assert vectors["request"] == request(base, corpus["rows"][0]["input"])
    verify_cases(vectors, name, question["labels"])
    for reverse in (False, True):
        counts = replay(corpus["rows"], configs, name, reverse)
        assert counts == corpus["counts"]
        assert sum(counts.values()) == len(corpus["rows"])
    print(f"ok    {len(vectors['cases'])} choice cases; four paired tickets in both orders")


if __name__ == "__main__":
    main(sys.argv[1])
