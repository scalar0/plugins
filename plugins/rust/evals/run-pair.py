"""Run a Rust skill evaluation in two fresh Codex workspaces."""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import tomllib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

EVALS = Path(__file__).resolve().parent
SKILLS = EVALS.parent / "skills"
SIDES = ("baseline", "enabled")


def cli_options(args, disabled):
    options = [
        "-m",
        args.model,
        "-c",
        f"model_reasoning_effort={json.dumps(args.effort)}",
        "-c",
        "skills.max_context_tokens=10000",
    ]
    if disabled:
        config_dir = Path(os.environ.get("CODEX_HOME", Path.home() / ".codex"))
        config = config_dir / "config.toml"
        settings = tomllib.loads(config.read_text()) if config.is_file() else {}
        entries = list(settings.get("skills", {}).get("config", []))
        entries.extend({"path": path, "enabled": False} for path in sorted(disabled))
        records = [
            "{"
            + ",".join(
                f"{key}={json.dumps(value, ensure_ascii=False)}"
                for key, value in entry.items()
            )
            + "}"
            for entry in entries
        ]
        options.extend(["-c", "skills.config=[" + ",".join(records) + "]"])
    return options


def catalog(work, out, options):
    with (out / "catalog.stderr").open("ab") as errors:
        prompt = subprocess.run(
            ["codex", "-C", work, *options, "debug", "prompt-input"],
            stdout=subprocess.PIPE,
            stderr=errors,
            check=True,
        )
    rows = (
        subprocess.run(
            ["jq", "-r", "-f", EVALS / "catalog.jq"],
            input=prompt.stdout,
            stdout=subprocess.PIPE,
            check=True,
        )
        .stdout.decode()
        .splitlines()
    )
    (out / "catalog.tsv").write_text("\n".join(rows) + "\n")
    return [row.split("\t", 2) for row in rows]


def verified_options(args, workspaces, peers, targets):
    expected_baseline = peers if args.baseline_skills_dir else peers - targets
    disabled = set()
    while True:
        options = cli_options(args, disabled)
        catalogs = {
            side: catalog(work, args.results / side, options)
            for side, work in workspaces.items()
        }
        copies = set()
        normalized = {}
        for side, rows in catalogs.items():
            root = workspaces[side] / ".agents" / "skills"
            visible = set()
            common = set()
            for name, description, path in rows:
                short = name.removeprefix("rust:")
                if short in peers:
                    if Path(path) != root / short / "SKILL.md":
                        copies.add(path)
                        continue
                    visible.add(short)
                    if short in targets:
                        continue
                    path = f"local/{short}/SKILL.md"
                common.add((name, description, path))
            normalized[side] = common, visible
        if copies:
            if copies & disabled:
                raise ValueError(
                    "An installed skill still appears after its path override"
                )
            disabled.update(copies)
            continue
        baseline, base_visible = normalized["baseline"]
        enabled, new_visible = normalized["enabled"]
        if (
            baseline != enabled
            or base_visible != expected_baseline
            or new_visible != peers
        ):
            raise ValueError("Catalog mismatch. Inspect each side's catalog.tsv")
        return options


def run_side(work, out, prompt, options):
    with (
        (out / "events.jsonl").open("wb") as events,
        (out / "stderr.txt").open("wb") as errors,
    ):
        run = subprocess.run(
            [
                "codex",
                "exec",
                *options,
                "--ephemeral",
                "--json",
                "--skip-git-repo-check",
                "--sandbox",
                "workspace-write",
                "-C",
                work,
                "-o",
                out / "answer.txt",
                "-",
            ],
            input=prompt,
            stdout=events,
            stderr=errors,
            check=False,
        )
    (out / "exit-code.txt").write_text(f"{run.returncode}\n")
    if run.returncode:
        return False
    with (
        (out / "skill-commands.txt").open("wb") as commands,
        (out / "stderr.txt").open("ab") as errors,
    ):
        completed = subprocess.run(
            ["jq", "-nr", "-f", EVALS / "trace.jq", out / "events.jsonl"],
            stdout=commands,
            stderr=errors,
            check=False,
        )
    return (
        completed.returncode == 0
        and (out / "answer.txt").is_file()
        and (out / "answer.txt").stat().st_size > 0
    )


def run_pair(args):
    source = (args.case / "input").resolve()
    prompt = args.case / "prompt.txt"
    peers = {
        path.name for path in args.skills_dir.iterdir() if (path / "SKILL.md").is_file()
    }
    targets = set(args.skills)
    if not source.is_dir() or not prompt.is_file() or not targets <= peers:
        raise ValueError(
            "Supply a case with prompt.txt and input/, and known Rust skill names"
        )
    if args.baseline_skills_dir:
        missing = sorted(
            name
            for name in targets
            if not (args.baseline_skills_dir / name / "SKILL.md").is_file()
        )
        if missing:
            raise ValueError(f"Missing baseline skill files for {', '.join(missing)}")
    if (
        (source / ".agents").exists()
        or source.is_relative_to(args.results)
        or args.results.is_relative_to(args.case)
    ):
        raise ValueError(
            "Keep the result directory and skill catalog outside the case input"
        )
    args.results.mkdir(parents=True, exist_ok=False)
    workspaces = {}
    try:
        task = prompt.read_bytes()
        (args.results / "prompt.txt").write_bytes(task)
        (args.results / "settings.txt").write_text(
            f"Model {args.model}\nReasoning {args.effort}\nCandidates {' '.join(sorted(targets))}\n"
            f"Baseline candidates {args.baseline_skills_dir or 'omitted'}\n"
        )
        for side in SIDES:
            out = args.results / side
            out.mkdir()
            work = Path(tempfile.mkdtemp(prefix="rust-case-"))
            workspaces[side] = work
            (out / "workspace-origin.txt").write_text(f"{work}\n")
        baseline = workspaces["baseline"]
        enabled = workspaces["enabled"]
        shutil.copytree(source, baseline, dirs_exist_ok=True)
        peer_dir = baseline / ".agents" / "skills"
        peer_dir.mkdir(parents=True)
        for name in sorted(peers - targets):
            shutil.copytree(args.skills_dir / name, peer_dir / name)
        shutil.copytree(baseline, enabled, dirs_exist_ok=True)
        for name in sorted(targets):
            if args.baseline_skills_dir:
                shutil.copytree(args.baseline_skills_dir / name, peer_dir / name)
            shutil.copytree(
                args.skills_dir / name, enabled / ".agents" / "skills" / name
            )
        options = verified_options(args, workspaces, peers, targets)
        with ThreadPoolExecutor(max_workers=2) as pool:
            tasks = [
                pool.submit(
                    run_side, workspaces[side], args.results / side, task, options
                )
                for side in SIDES
            ]
            completed = [task.result() for task in tasks]
        if not all(completed):
            raise ValueError("Incomplete pair. Inspect exit codes, traces, and stderr")
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        (args.results / "status.txt").write_text(f"incomplete\n{error}\n")
        raise
    finally:
        for side, work in workspaces.items():
            shutil.move(str(work), args.results / side / "workspace")
    (args.results / "status.txt").write_text("complete\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("case", type=Path)
    parser.add_argument("results", type=Path, help="New result directory for this pair")
    parser.add_argument("skills", nargs="+", help="Rust skill directory names")
    parser.add_argument(
        "--skills-dir", type=Path, default=SKILLS, help="Rust skill source or snapshot"
    )
    parser.add_argument(
        "--baseline-skills-dir",
        type=Path,
        help="Directory with the previous version of every candidate for an edit",
    )
    parser.add_argument("--model", default="gpt-6.2-sol")
    parser.add_argument("--effort", default="max")
    args = parser.parse_args()
    args.case = args.case.resolve()
    args.results = args.results.resolve()
    if args.baseline_skills_dir:
        args.baseline_skills_dir = args.baseline_skills_dir.resolve()
    try:
        run_pair(args)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(error, file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
