"""Check the marketplace that Claude Code and Codex share.

Claude Code reads the plugin entries of .claude-plugin/marketplace.json.
Codex reads the same file through .agents/plugins/marketplace.json, and the
root plugin.json and mcp.json of each plugin.
"""

import json
import shutil
import subprocess
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[1]
MARKETPLACE = REPO / ".claude-plugin/marketplace.json"
ENTRIES = json.loads(MARKETPLACE.read_text())["plugins"]


def test_codex_reads_the_same_file():
    """Codex reads .agents/plugins first; it must be the Claude Code file."""
    codex = REPO / ".agents/plugins/marketplace.json"
    assert codex.is_symlink()
    assert codex.resolve() == MARKETPLACE.resolve()


@pytest.mark.parametrize("entry", ENTRIES, ids=[e["name"] for e in ENTRIES])
def test_entry_matches_the_plugin(entry):
    """Claude Code shows the entry, Codex the plugin.json; they must agree."""
    assert entry["source"].startswith("./")
    plugin_dir = REPO / entry["source"]
    manifest = json.loads((plugin_dir / "plugin.json").read_text())
    assert entry["name"] == manifest["name"] == plugin_dir.name
    assert entry["description"] == manifest["description"]


@pytest.mark.parametrize("entry", ENTRIES, ids=[e["name"] for e in ENTRIES])
def test_claude_loads_every_mcp_server(entry):
    """Claude Code reads mcp.json only through the entry's mcpServers path."""
    path = REPO / entry["source"] / "mcp.json"
    servers = json.loads(path.read_text())["mcpServers"] if path.exists() else {}
    assert (entry.get("mcpServers") == "./mcp.json") == bool(servers)


def test_no_generated_claude_manifests():
    """A .claude-plugin/plugin.json would bring back a second manifest."""
    assert not list(REPO.glob("plugins/*/.claude-plugin"))


@pytest.mark.skipif(shutil.which("claude") is None, reason="needs the claude CLI")
def test_claude_accepts_the_marketplace():
    """Claude Code's own validator is the independent check of the format."""
    result = subprocess.run(
        ["claude", "plugin", "validate", str(REPO)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == 0, result.stdout + result.stderr
