import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest


@pytest.fixture
def pair(tmp_path):
    here = Path(__file__).resolve().parent
    cli = tmp_path / "bin" / "codex"
    cli.parent.mkdir()
    shutil.copyfile(here / "fake-codex", cli)
    cli.chmod(0o755)
    for name in ("candidate", "neighbor"):
        skill = tmp_path / "skills" / name
        skill.mkdir(parents=True)
        (skill / "SKILL.md").write_text(name)
    case = tmp_path / "case"
    (case / "input").mkdir(parents=True)
    (case / "input" / "source.txt").write_text("original\n")
    (case / "prompt.txt").write_bytes(b"Task.\nSecond line.\n")
    (case / "criteria.md").write_text("Private rubric")
    results = tmp_path / "results"

    def run(fault="", skills=("candidate",), baseline_skills_dir=None):
        baseline_options = (
            ["--baseline-skills-dir", baseline_skills_dir]
            if baseline_skills_dir is not None
            else []
        )
        return subprocess.run(
            [
                sys.executable,
                here.parent / "run-pair.py",
                case,
                results,
                *skills,
                "--skills-dir",
                tmp_path / "skills",
                *baseline_options,
            ],
            env={
                **os.environ,
                "PATH": f"{cli.parent}:{os.environ['PATH']}",
                "PAIR_TEST_FAULT": fault,
            },
            capture_output=True,
            check=False,
        )

    return run, case, results


def test_isolates_catalogs_tasks_and_results(pair):
    run, case, results = pair
    result = run()
    assert result.returncode == 0, result.stderr
    assert (results / "status.txt").read_text() == "complete\n"
    assert (results / "prompt.txt").read_bytes() == (case / "prompt.txt").read_bytes()
    for name in ("baseline", "enabled"):
        side = results / name
        assert (side / "answer.txt").read_bytes() == (case / "prompt.txt").read_bytes()
        assert (side / "workspace/source.txt").read_text() == name
        assert (side / "exit-code.txt").read_text() == "0\n"
        catalog = (side / "catalog.tsv").read_text()
        assert "/installed/" not in catalog
        assert "neighbor" in catalog
        assert ("candidate" in catalog) == (name == "enabled")
        commands = (side / "skill-commands.txt").read_text()
        assert ("cat .agents/skills/candidate/SKILL.md" in commands) == (
            name == "enabled"
        )
    assert (case / "input/source.txt").read_text() == "original\n"


def test_group_excludes_all_candidates_from_baseline(pair):
    run, _, results = pair
    result = run(skills=("candidate", "neighbor"))
    assert result.returncode == 0, result.stderr
    assert (results / "baseline/catalog.tsv").read_text().strip() == ""
    enabled = (results / "enabled/catalog.tsv").read_text()
    assert "candidate" in enabled and "neighbor" in enabled


def test_edit_compares_previous_and_proposed_skill_versions(pair, tmp_path):
    run, _, results = pair
    previous = tmp_path / "previous" / "candidate"
    (previous / "references").mkdir(parents=True)
    (previous / "SKILL.md").write_text("previous candidate")
    (previous / "references" / "details.md").write_text("Previous instructions")

    result = run(baseline_skills_dir=previous.parent)

    assert result.returncode == 0, result.stderr
    for side, version in (("baseline", "previous candidate"), ("enabled", "candidate")):
        out = results / side
        catalog = (out / "catalog.tsv").read_text()
        assert f"candidate\t{version}\t" in catalog
        assert "/installed/" not in catalog
        local_skills = out / "workspace/.agents/skills"
        assert (local_skills / "candidate/SKILL.md").read_text() == version
        assert (local_skills / "neighbor/SKILL.md").read_text() == "neighbor"
        assert (
            "cat .agents/skills/candidate/SKILL.md"
            in (out / "skill-commands.txt").read_text()
        )
    assert (
        results / "baseline/workspace/.agents/skills/candidate/references/details.md"
    ).read_text() == "Previous instructions"
    assert not (
        results / "enabled/workspace/.agents/skills/candidate/references"
    ).exists()


def test_edit_rejects_missing_baseline_skill_before_running(pair, tmp_path):
    run, _, results = pair
    previous = tmp_path / "previous"
    previous.mkdir()

    result = run(baseline_skills_dir=previous)

    assert result.returncode != 0
    assert b"Missing baseline skill files for candidate" in result.stderr
    assert not list(results.glob("*/events.jsonl"))


@pytest.mark.parametrize("fault", ["leak", "mismatch"])
def test_contaminated_catalog_prevents_both_sessions(pair, fault):
    run, _, results = pair
    assert run(fault).returncode != 0
    assert not list(results.glob("*/events.jsonl"))
    assert (results / "status.txt").read_text().startswith("incomplete\n")


def test_incomplete_trace_with_successful_exit_preserves_evidence(pair):
    run, _, results = pair
    assert run("partial").returncode != 0
    assert (results / "enabled/exit-code.txt").read_text() == "0\n"
    assert "turn.started" in (results / "enabled/events.jsonl").read_text()
    assert (results / "status.txt").read_text().startswith("incomplete\n")


def test_failed_side_keeps_its_own_evidence(pair):
    run, _, results = pair
    assert run("fail").returncode != 0
    assert (results / "enabled/exit-code.txt").read_text() == "7\n"
    assert "candidate failed" in (results / "enabled/stderr.txt").read_text()
    assert "turn.failed" in (results / "enabled/events.jsonl").read_text()
    assert (results / "baseline/exit-code.txt").read_text() == "0\n"
    assert (results / "status.txt").read_text().startswith("incomplete\n")
