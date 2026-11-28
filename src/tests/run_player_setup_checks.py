#!/usr/bin/env python3
"""Run focused Linux input/solo regressions without touching player storage."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
CHECKS = ("player_setup", "jump_assists", "contextual_interaction",
          "front_end_navigation", "two_levels")
TEARDOWN_ERROR = re.compile(r"ERROR: [1-9][0-9]* resources still in use at exit \(run with --verbose for details\)\.")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def failure_diagnostics(check, stdout, stderr):
    failures = []
    for is_stderr, stream in ((False, stdout), (True, stderr)):
        for line in stream.decode(errors="replace").splitlines():
            if any(token in line for token in ("SCRIPT ERROR", "Parse Error", "FAIL:")):
                failures.append(line)
            # Godot prefixes engine errors with ERROR:. Library messages such as
            # GameMode ERROR: are retained in stderr outside this classification.
            elif line.lstrip().startswith("ERROR:"):
                if is_stderr and check == "two_levels" and TEARDOWN_ERROR.fullmatch(line):
                    continue
                failures.append(line)
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    if platform.system() != "Linux":
        parser.error("XDG storage isolation is verified only on Linux; no checks started.")
    engine = args.godot.resolve()
    args.output.mkdir(parents=True, exist_ok=True)
    sandbox = Path(tempfile.mkdtemp(prefix="path-of-light-21-"))
    files = subprocess.check_output(
        ["git", "ls-files", "-c", "-o", "--exclude-standard", "-z"], cwd=ROOT
    ).decode().split("\0")
    sources = {name: sha(ROOT / name) for name in sorted(set(files))
               if name and (ROOT / name).is_file() and not name.startswith("docs/verification/")}
    report = {
        "base_commit": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        "source_files_sha256": sources,
        "source_manifest_sha256": hashlib.sha256(json.dumps(sources, sort_keys=True, separators=(",", ":")).encode()).hexdigest(),
        "engine_version": subprocess.check_output([str(engine), "--version"], text=True).strip(),
        "engine_sha256": sha(engine), "platform": platform.platform(), "results": [],
    }
    for name in CHECKS:
        env = os.environ.copy()
        isolated = {f"XDG_{kind.upper()}_HOME": str(sandbox / name / kind)
                    for kind in ("data", "config", "cache")}
        env.update(isolated)
        cmd = [str(engine), "--headless", "--path", str(ROOT), "--script",
               f"res://src/tests/scripts/{name}_integration.gd"]
        try:
            process = subprocess.run(cmd, cwd=ROOT, env=env, capture_output=True, timeout=90)
            stdout, stderr, code = process.stdout, process.stderr, process.returncode
        except subprocess.TimeoutExpired as exc:
            stdout, stderr, code = exc.stdout or b"", exc.stderr or b"", "timeout"
        for stream, data in (("stdout", stdout), ("stderr", stderr)):
            (args.output / f"{name}.{stream}.log").write_bytes(data)
        diagnostics = failure_diagnostics(name, stdout, stderr)
        lines = stdout.decode(errors="replace").splitlines() + stderr.decode(errors="replace").splitlines()
        passes = [line for line in lines if "PASS:" in line]
        passed = code == 0 and not diagnostics and bool(passes)
        report["results"].append({"name": name, "command": cmd, "environment": isolated,
                                  "exit_code": code, "passed": passed,
                                  "diagnostics": diagnostics, "pass_lines": passes,
                                  "stdout_sha256": hashlib.sha256(stdout).hexdigest(),
                                  "stderr_sha256": hashlib.sha256(stderr).hexdigest()})
        print(f"{name}: {'PASS' if passed else 'FAIL'}", flush=True)
    report["all_passed"] = all(result["passed"] for result in report["results"])
    (args.output / "results.json").write_text(json.dumps(report, indent=2) + "\n")
    return 0 if report["all_passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
