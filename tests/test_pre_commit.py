"""Exercise the Git index and hook outside the skill tests."""

import os
import shutil
import subprocess
from pathlib import Path

import pytest

HOOK = Path(__file__).resolve().parents[1] / ".githooks/pre-commit"
pytestmark = pytest.mark.skipif(
    shutil.which("prettier") is None, reason="Prettier is required for the hook tests."
)


@pytest.fixture
def hook_repo(tmp_path):
    env = {
        key: value for key, value in os.environ.items() if not key.startswith("GIT_")
    }

    def git(*args):
        return subprocess.run(
            ["git", *args], cwd=tmp_path, env=env, capture_output=True, check=True
        ).stdout

    def run_hook():
        return subprocess.run(
            [HOOK], cwd=tmp_path, env=env, capture_output=True, check=False
        )

    git("init", "--quiet")
    config = tmp_path / ".prettierrc"
    config.write_text('{ "semi": false }\n')
    git("add", "--", config.name)
    return git, run_hook


def test_refresh_does_not_block_a_formatted_staged_file(tmp_path, hook_repo):
    """A raw refresh or an unstaged edit can block a valid staged commit."""
    git, run_hook = hook_repo
    updater = tmp_path / "example/scripts/update.sh"
    updater.parent.mkdir(parents=True)
    updater.write_text("printf '#  Downloaded\\n' > workflow-syntax.md\n")
    (tmp_path / ".gitattributes").write_text("*.js text eol=crlf\n")
    draft = tmp_path / "-draft [example].js"
    draft.write_text("const value = 1\n")
    git("add", "--", ".gitattributes", draft.name)
    draft.write_text("const  value=1\n")
    (tmp_path / ".prettierrc").write_text('{ "semi": true }\n')

    result = run_hook()

    assert result.returncode == 0, result.stdout + result.stderr
    assert (tmp_path / "workflow-syntax.md").read_text() == "#  Downloaded\n"
    assert git("show", f":{draft.name}") == b"const value = 1\n"
    assert draft.read_text() == "const  value=1\n"


def test_rejects_bad_staged_content_after_a_worktree_fix(tmp_path, hook_repo):
    """An unstaged repair can hide a format error in the index."""
    git, run_hook = hook_repo
    draft = tmp_path / "draft.js"
    draft.write_text("const  value=1\n")
    git("add", "--", draft.name)
    draft.write_text("const value = 1\n")

    result = run_hook()

    assert result.returncode == 1, result.stdout + result.stderr
    assert b"draft.js" in result.stderr
    assert git("show", ":draft.js") == b"const  value=1\n"
    assert draft.read_text() == "const value = 1\n"
