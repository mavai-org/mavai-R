"""Replay the labelled museum requests against a local mavai-mock-lm 0.1.0 binary."""
import argparse
import json
import subprocess
from pathlib import Path
from urllib.request import ProxyHandler, build_opener, Request

import yaml


def replay(binary):
    version = subprocess.check_output([binary, "--version"], text=True).strip()
    if version.split()[-1] != "0.1.0":
        raise ValueError(f"Expected mavai-mock-lm 0.1.0, got {version}")
    corpus = Path("inst/formats/corpus")
    labels = yaml.safe_load((corpus / "bindings/trials.yaml").read_text())
    material = Path("inst/judgements")
    instruction = (material / "request/fixed-text-1.txt").read_text().rstrip("\n")
    mock = subprocess.Popen([binary, "--config", "inst/formats/mock/museum.yaml"],
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    try:
        address = mock.stdout.readline().strip()
        if not address.startswith("http://127.0.0.1:"):
            raise RuntimeError("Loopback server did not start")
        client = build_opener(ProxyHandler({}))
        sent = []

        def ask(model, system, user):
            body = {"model": model, "messages": [{"role": "system", "content": system},
                                                  {"role": "user", "content": user}]}
            sent.append(body)
            request = Request(address + "/v1/chat/completions", json.dumps(body).encode(),
                              headers={"Content-Type": "application/json"})
            with client.open(request, timeout=5) as reply:
                return json.load(reply)["choices"][0]["message"]["content"]

        services = yaml.safe_load((corpus / "valid/services-museum.yaml").read_text())["services"]
        desk = services["visitor-desk"]["configuration"]
        catalogue = services["catalogue"]["configuration"]
        retrieval = labels["retrieval"]
        for file in retrieval["contracts"]:
            contract = yaml.safe_load((corpus / "valid" / file).read_text())
            for observation in retrieval["observations"]:
                entry = contract["inputs"][observation["inputIndex"]]
                response = ask(catalogue["model"], catalogue["system-prompt"], entry["input"])
                selected = json.loads(response)
                assert selected == json.loads(retrieval["serviceResponse"])
                if "expected" in entry:
                    operand = entry["expected"]["equals-set"]
                else:
                    form = contract["criteria"][0]["postconditions"][1]
                    operand = entry["values"][form["equals-set"]["from-input"]]
                score = "pass" if set(selected) == set(operand) else "fail"
                assert score == observation["expected-passages"]
        for scenario in ["visitor", "repeat"]:
            case = labels[scenario]
            contract = yaml.safe_load((corpus / "valid" / case["contract"]).read_text())
            for trial in case["observations"]:
                entry = contract["inputs"][trial["inputIndex"]]
                question = entry["input"]
                response = ask(desk["model"], desk["system-prompt"], question)
                assert response == trial["response"]
                for criterion in contract["criteria"]:
                    form = criterion.get("postconditions", [criterion])[0]
                    judge = form["judge"]
                    config = services[judge]["configuration"]
                    stock = config["system-prompt"]["stock"].split("/")[1]
                    system = (material / "stock" / (stock + ".md")).read_text()
                    fields = {"input": question, "response": response}
                    if "rubric" in form:
                        value = entry["values"][form["rubric"]["from-input"]]
                        if isinstance(value, dict):
                            value = (corpus / "valid" / value["file"]).read_bytes().decode()
                        fields["rubric"] = value
                    assert ("rubric" in fields) == (judge == "equivalent")
                    if judge == "equivalent":
                        assert fields["rubric"] == trial["equivalentRubric"]
                    reply = ask(config["model"], system, instruction + "\n\n" + json.dumps(fields))
                    assert json.loads(reply)["verdict"] == trial[judge]
        with client.open(address + "/__mock/requests", timeout=5) as reply:
            records = json.load(reply)
        assert [record["body"] for record in records] == sent
        print(f"{len(sent)} loopback request bodies and all labelled judge outcomes verified")
    finally:
        mock.terminate()
        mock.wait(timeout=5)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary")
    replay(parser.parse_args().binary)
