#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  printf 'Usage: analyze.sh <run_dir>\n' >&2
  exit 1
fi

if ! command -v jq >/dev/null; then
  printf 'Install jq to run analyze.sh.\n' >&2
  exit 1
fi

export LC_NUMERIC=C
script_dir="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
run_dir="$1"
input_dir="$run_dir"
if [[ $input_dir != /* ]]; then
  input_dir="$PWD/$input_dir"
fi

ncores="$(jq -er '.ncores' "$input_dir/meta.json")"
scratch="$(mktemp -d "$input_dir/.analyze.XXXXXX")"
trap 'rm -rf -- "$scratch"' EXIT

read_profile() {
  gzip -dc -- "$input_dir/profile_jobs_$1.json.gz" |
    jq -e -L "$script_dir" 'include "analyze"; profile'
}

input_or_empty() {
  if [[ -f $input_dir/$1 ]]; then
    printf '%s\n' "$input_dir/$1"
  else
    printf '/dev/null\n'
  fi
}

if ! read_profile "$ncores" >"$scratch/profile.json" 2>/dev/null ||
   ! jq -e '.actions | length > 0' "$scratch/profile.json" >/dev/null; then
  read_profile 1 >"$scratch/profile.json" 2>/dev/null ||
    printf '{"actions":[],"peak":0}\n' >"$scratch/profile.json"
fi

jq -n -L "$script_dir" 'include "analyze"; execution' \
  "$(input_or_empty exec_jobs_1.json)" >"$scratch/execution.json"

jq -n -e -L "$script_dir" \
  --arg run_dir "$run_dir" \
  --slurpfile meta "$input_dir/meta.json" \
  --slurpfile profile "$scratch/profile.json" \
  --slurpfile execution "$scratch/execution.json" \
  --rawfile sweep "$input_dir/sweep.csv" \
  --rawfile rules "$(input_or_empty rules.txt)" \
  --rawfile graph "$(input_or_empty graph.dot)" \
  --rawfile explain "$(input_or_empty explain.txt)" \
  --rawfile noop "$(input_or_empty noop.log)" \
  'include "analyze";
   report($meta[0]; $sweep | sweep; $profile[0]; $execution[0];
          fanout($rules; $graph); $explain; $noop; $run_dir)' >"$scratch/report.json"

# Publish the complete report in one operation.
mv -f -- "$scratch/report.json" "$input_dir/report.json"
report="$input_dir/report.json"

format() {
  if [[ $1 == null ]]; then
    printf 'NA'
  else
    printf '%.2f%s' "$1" "${2:-}"
  fi
}

target="$(jq -r '.target' "$report")"
IFS=$'\t' read -r cores wall cp work observed headroom available knee < <(
  jq -r '[.cores, .numbers.wall_s, .numbers.critical_path_s, .numbers.total_work_s,
          .derived.observed_parallelism, .derived.headroom_factor, .derived.available_parallelism,
          (.derived.sweep_knee_jobs // "None")] | map(tostring) | @tsv' "$report"
)

printf '\noptimal_build_check report for %s (%s cores)\n\n' "$target" "$cores"
printf 'The three numbers\n'
printf '  wall          %s\n' "$(format "$wall" s)"
printf '  critical path %s   (floor at --jobs=1)\n' "$(format "$cp" s)"
printf '  total work    %s   (--jobs=1 wall)\n\n' "$(format "$work" s)"
printf 'How far from optimal\n'
printf '  observed parallelism  %s  (cores effectively used)\n' "$(format "$observed")"
printf '  headroom factor       %sx (wall / critical path)\n' "$(format "$headroom")"
printf '  available parallelism %s  (cores that still help)\n' "$(format "$available")"
printf '  --jobs sweep knee     %s jobs\n\n' "$knee"

printf 'Sweep\n'
while IFS=$'\t' read -r jobs wall cp; do
  printf '  jobs=%-4s wall=%-10s cp=%s\n' "$jobs" "$(format "$wall" s)" "$(format "$cp" s)"
done < <(jq -r '.sweep[] | [.jobs, .wall, .cp] | map(tostring) | @tsv' "$report")

printf '\nQ4a Heaviest actions by time (* marks critical path actions)\n'
while IFS= read -r -d '' mark && IFS= read -r -d '' duration && IFS= read -r -d '' name; do
  printf '  %s %7.3fs  %s\n' "$mark" "$duration" "$name"
done < <(
  jq -j '.answers.Q4_critical_path.heaviest_on_path[:5][] |
         (if .on_critical_path then "*" else " " end), "\u0000", .dur_s, "\u0000", .name[:70], "\u0000"' "$report"
)

printf '\nQ4b Highest fan-out (targets that rebuild when this target changes)\n'
if jq -e '.answers.Q4_critical_path.highest_fanout | length > 0' "$report" >/dev/null; then
  while IFS=$'\t' read -r count label; do
    printf '    %4s deps  %s\n' "$count" "$label"
  done < <(jq -r '.answers.Q4_critical_path.highest_fanout[:5][] | [.fanout, .label] | @tsv' "$report")
else
  printf '    Run collect.sh to get graph data.\n'
fi

IFS=$'\t' read -r execution overhead share < <(
  jq -r '[.execution_s, .overhead_s, .execution_share] | map(tostring) | @tsv' "$scratch/execution.json"
)
printf '\nExecution vs overhead: exec=%s overhead=%s (exec share %s)\n' \
  "$(format "$execution" s)" "$(format "$overhead" s)" "$(format "$share")"

IFS=$'\t' read -r count hermetic < <(
  jq -r '.answers.Q5_redo_unchanged |
         [.noop_reexecuted_actions, (if .hermetic then "hermetic" else "non-hermetic" end)] | @tsv' "$report"
)
printf 'No-op rebuild re-executed actions: %s (%s)\n' "$count" "$hermetic"
printf '\nFull report: %s/report.json\n\n' "$run_dir"
