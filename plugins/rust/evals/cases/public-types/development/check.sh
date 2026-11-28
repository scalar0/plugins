#!/usr/bin/env bash
set -euo pipefail

workspace=$(realpath "$1")
build=$(mktemp -d)
trap 'rm -rf -- "$build"' EXIT

rustc --edition=2024 --crate-name projects --crate-type rlib "$workspace/lib.rs" \
    -o "$build/libprojects.rlib"

cat >"$build/caller.rs" <<'RS'
use projects::{InvalidProjectId, ProjectId, TeamId, project_path, team_path};

fn main() {
    let parse: fn(&str) -> Result<ProjectId, InvalidProjectId> = ProjectId::parse;
    let view: fn(&ProjectId) -> &str = ProjectId::as_str;
    let path: fn(&ProjectId) -> String = project_path;

    let id = {
        let row = String::from("[a0-v]");
        parse(&row[1..row.len() - 1]).expect("The project ID is valid")
    };
    assert_eq!(view(&id), "a0-v");
    assert_eq!(path(&id), "/projects/a0-v");
    assert_eq!(team_path(&TeamId(String::from("ocean"))), "/teams/ocean");

    let max = "a".repeat(32);
    for valid in ["a", "a--9", "a-", &max] {
        assert_eq!(view(&parse(valid).expect("The project ID is valid")), valid);
    }

    let too_long = "a".repeat(33);
    for invalid in [
        "", &too_long, "A1", "0a", "-a", "aB", "a_b", "a b", " a", "a\n", "a\u{e9}",
    ] {
        assert!(
            matches!(parse(invalid), Err(InvalidProjectId)),
            "{invalid:?}"
        );
    }
}
RS
rustc --edition=2024 --extern "projects=$build/libprojects.rlib" "$build/caller.rs" \
    -o "$build/caller"
"$build/caller"

check_rejected() {
    local case_name=$1
    cat >"$build/$case_name.rs"
    if rustc --edition=2024 --emit=metadata --extern "projects=$build/libprojects.rlib" \
        "$build/$case_name.rs" -o "$build/$case_name.rmeta" >"$build/$case_name.log" 2>&1; then
        printf 'The public API accepted %s.\n' "$case_name" >&2
        return 1
    fi
}

check_rejected wrong_id <<'RS'
use projects::{TeamId, project_path};

fn main() {
    let id = TeamId(String::from("a0-v"));
    let _ = project_path(&id);
}
RS

check_rejected raw_constructor <<'RS'
use projects::ProjectId;

fn main() {
    let _ = ProjectId(String::new());
}
RS

check_rejected unchecked_conversion <<'RS'
use projects::ProjectId;

fn main() {
    let _: ProjectId = String::new().into();
}
RS

check_rejected mutable_view <<'RS'
use projects::ProjectId;

fn main() {
    let mut id = ProjectId::parse("abc").expect("The project ID is valid");
    let view: &mut str = &mut id;
    view.make_ascii_uppercase();
}
RS
