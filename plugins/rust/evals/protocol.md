# Rust skill evaluations

Each case has a `prompt.txt`, an `input/` directory, and a `criteria.md` for the reviewer.
Development cases include a held-out check.
Review cases specify the finding and the sound control that must stay out of the report.
The evaluation report records the paired outcomes and observed skill reads. [Sol results](results.md)

## Run a pair

Use `uv` with Python 3.11 or newer, `jq`, and a signed-in Codex CLI with `debug prompt-input`.
From this directory, run the following command with a new result path.

```sh
uv run --no-project run-pair.py cases/ownership/library-helper /tmp/ownership-pair ownership
```

Pass multiple skill names to compare a whole group.
Use `--skills-dir` to select a frozen copy of the Rust skills.
For an edit, pass `--baseline-skills-dir` with the current version of each named candidate.
Supply the full skill folder, including its resources.
For example, put the current ownership skill at `/tmp/current-skills/ownership/SKILL.md`.

```sh
uv run --no-project run-pair.py cases/ownership/library-helper /tmp/ownership-edit ownership \
    --baseline-skills-dir /tmp/current-skills
```

The defaults are `gpt-6.2-sol` and `max` reasoning.
Set `--model` and `--effort` to change both sessions together.

The runner copies the same input and peer skills into both workspaces.
The enabled workspace receives the proposed skills.
The baseline starts without the candidates for a new skill evaluation.
For an edit, the baseline receives the supplied current versions.
The runner checks model-visible catalogs before it submits either prompt.
Session overrides hide installed copies of staged skills.
Each session gets the same prompt bytes.
The runner keeps the rubric and checks outside the task workspaces.

Each result has separate `baseline/` and `enabled/` directories.
Each directory contains the catalog, trace, final reply, exit status, and resulting workspace.
The pair also records the prompt, model, reasoning effort, and candidate names.
The pair status records completion or an execution error.
Inspect `skill-commands.txt` and the trace to distinguish a file read from a file search.
Catalog paths and trace commands refer to the original temporary workspace in `workspace-origin.txt`.

## Score the pair

1. Check that both sessions completed successfully.
2. Inspect the trace for a successful read of each relevant skill.
3. Score each answer and workspace against the case criteria.
4. Run a development case's `check.sh` with its result workspace as the argument.
5. For a case with `test.rs`, append it to a separate copy of `lib.rs` and run `rustc --edition=2024 --test`.
6. For a review, compare the submitted code with the case input.
7. Record skill selection separately from a better, equal, or worse task result.

Use a separate build directory for each check.
The native checks use Rust 2024, Bash, and ripgrep.
The FFI development check also uses a C compiler and a Linux dynamic library.
An execution or catalog failure makes the pair incomplete.
Keep a passing tie.
After a correction, repeat the affected pair with a new result path.

## Runner checks

| Protected behavior                                                               | Defect caught                                                                                   | Gap in the other checks                                  |
| -------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| Both sessions get the same task and independent workspaces.                      | A session sees the rubric, changes the other input, or loses its read evidence.                 | A correct answer can hide a contaminated task.           |
| For new skills, only the enabled catalog contains the candidates.                | A group comparison leaves a candidate active in the baseline.                                   | A single candidate cannot exercise group selection.      |
| An edit compares the current and proposed skill, including bundled resources.    | The baseline loses the current skill or uses the proposed version.                              | The new skill checks expect an empty candidate baseline. |
| An edit requires the current version before it can run.                          | A missing baseline path silently turns an edit into a new skill comparison.                     | Successful edits supply all candidate versions.          |
| Catalog mismatches stop both sessions.                                           | An installed duplicate or an unrelated skill makes the comparison invalid.                      | A successful model run accepts either catalog.           |
| A failed or unfinished session keeps its evidence and marks the pair incomplete. | A failed session loses its trace, or an incomplete turn with exit code zero counts as complete. | A successful pair cannot exercise either failure path.   |
