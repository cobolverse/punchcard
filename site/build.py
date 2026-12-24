#!/usr/bin/env python3
"""Build the GitHub Pages site: python3 site/build.py [--out _site]

Runs the example programs through bin/punchcard-run, the way the action does on a runner, and
keeps what each one logged, summarised and set. Needs cobc.
"""
import argparse
import json
import os
import pathlib
import shutil
import subprocess
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
PAGE = ["index.html", "kit.css", "theme.css", "kit.js", "app.js", "card.js", "fonts"]
RAISES = ["0", "2.5", "4.25", "10"]
YEARS = ["2026", "1999"]


def step(program, inputs=()):
    with tempfile.TemporaryDirectory() as tmp:
        files = {k: pathlib.Path(tmp, k) for k in ("GITHUB_OUTPUT", "GITHUB_STEP_SUMMARY", "GITHUB_ENV", "GITHUB_PATH")}
        for f in files.values():
            f.touch()
        env = {**os.environ, **{k: str(f) for k, f in files.items()}, "GITHUB_ACTIONS": "true", "PUNCHCARD_PROGRAM": f"examples/{program}.cbl",
               "PUNCHCARD_INPUTS": "\n".join(inputs), "PUNCHCARD_ARGS": "", "PUNCHCARD_FORMAT": "auto", "PUNCHCARD_FLAGS": ""}
        run = subprocess.run(["bin/punchcard-run"], cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        lines = files["GITHUB_OUTPUT"].read_text().splitlines()
        return {"log": run.stdout.replace(str(ROOT) + "/", ""), "rc": run.returncode, "outputs": json.loads(lines[1]),
                "summary": files["GITHUB_STEP_SUMMARY"].read_text(), "env": files["GITHUB_ENV"].read_text()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="_site")
    out = pathlib.Path(ap.parse_args().out).resolve()
    shutil.rmtree(out, ignore_errors=True)
    (out / "data").mkdir(parents=True)
    for name in PAGE:
        (shutil.copytree if (HERE / name).is_dir() else shutil.copy)(HERE / name, out / name)

    runs = {f"payroll {r} {y}": step("payroll", [f"raise-pct={r}", f"fiscal-year={y}"]) for r in RAISES for y in YEARS}
    runs["broken"], runs["abend"] = step("broken"), step("abend")
    assert all(r["rc"] == 0 for k, r in runs.items() if k.startswith("payroll")), runs
    assert runs["broken"]["rc"] and runs["abend"]["rc"], "these two are supposed to fail"
    commit = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    (out / "data/site.json").write_text(json.dumps({
        "commit": commit, "raises": RAISES, "years": YEARS, "runs": runs,
        "sources": {p: (ROOT / f"examples/{p}.cbl").read_text() for p in ("payroll", "broken", "abend")}}))
    print(f"built {out}: {len(runs)} runs")


if __name__ == "__main__":
    main()
