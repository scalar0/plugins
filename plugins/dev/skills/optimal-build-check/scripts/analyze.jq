def trim:
  gsub("^\\s+|\\s+$"; "");

def rounded($places):
  if . == null then null
  else
    pow(10; $places) as $scale
    | (. * $scale) as $scaled
    | ($scaled | floor) as $lower
    | if $scaled - $lower == 0.5 then
        # Use the multiplication error to identify exact ties.
        fma(.; $scale; -$scaled) as $error
        | ($lower + (if $error > 0 then 1 elif $error < 0 then 0 else ($lower % 2 | fabs) end)) / $scale
      else ($scaled | round) / $scale
      end
  end;

def sweep:
  [split("\n")[1:][] | trim | select(length > 0) | split(",")
    | map(if . == "NA" then null else tonumber end)
    | {jobs: .[0], wall: .[1], cp: .[2]}]
  | sort_by(.jobs)
  | if length == 0 then error("The sweep has no data rows.") else . end;

def knee:
  map(select(.wall != null and .wall != 0)) as $rows
  | first(
      range(1; $rows | length) as $i
      | $rows[$i - 1] as $previous
      | select($previous.wall > 0)
      | select(($previous.wall - $rows[$i].wall) / $previous.wall < 0.10)
      | $previous.jobs
    ) // $rows[-1].jobs;

def ratio($numerator; $denominator):
  if $numerator != null and $numerator != 0 and $denominator != null and $denominator != 0
  then $numerator / $denominator
  else null
  end;

def thread_key:
  [.pid, .tid] | tojson;

def action_name:
  sub("^action '(?<description>.*)'$"; "\(.description)");

def profile:
  (.traceEvents // []) as $events
  | (reduce ($events[] | select(.ph == "M" and .name == "thread_name")) as $event
      ({}; .[$event | thread_key] = $event.args.name)) as $threads
  | (reduce ($events[] | select(.ph == "X" and $threads[thread_key] == "Critical Path")) as $event
      ({}; .[$event.name // "" | action_name] = true)) as $critical
  | {
      actions: (
        [$events[]
          | select(.ph == "X" and $threads[thread_key] != "Critical Path" and .dur > 0)
          | select(.cat != "build phase marker" and .cat != "general information" and .cat != "thread_name")
          | {name: (.name // ""), dur_s: (.dur / 1e6)}
        ]
        | sort_by(-.dur_s)[:10]
        | map(.on_critical_path = ($critical[.name | action_name] // false) | .dur_s |= rounded(3))
      ),
      peak: (
        reduce ($events[] | select(.ph == "C" and (.name // "" | ascii_downcase | contains("action")))) as $event
          (0; [., ($event.args // {} | [.[] | numbers] | add // 0)] | max)
      )
    };

def duration:
  if type == "string" then (capture("^(?<seconds>[0-9.]+)").seconds | tonumber) // 0
  elif type == "object" then ((.seconds // 0) | tonumber) + ((.nanos // 0) | tonumber) / 1e9
  elif type == "number" then .
  else 0
  end;

def execution:
  # Keep the valid entries before the first JSON parse error.
  reduce (try inputs catch empty) as $spawn (
    {execution_s: 0, overhead_s: 0, top_spawns: []};
    ($spawn.metrics.executionWallTime | duration) as $exec
    | ($spawn.metrics.totalTime | duration) as $total
    | ([0, $total - $exec] | max) as $overhead
    | .execution_s += $exec
    | .overhead_s += $overhead
    | .top_spawns += [{
        label: (if ($spawn.targetLabel // "") == "" then $spawn.progressMessage // "" else $spawn.targetLabel end),
        mnemonic: ($spawn.mnemonic // ""),
        exec_s: ($exec | rounded(3)),
        overhead_s: ($overhead | rounded(3))
      }]
    | .top_spawns |= sort_by(-(.exec_s + .overhead_s))[:10]
  )
  | (.execution_s + .overhead_s) as $total
  | .execution_share = (if $total > 0 then .execution_s / $total else null end);

def fanout($rules_text; $graph):
  (reduce ($rules_text | split("\n")[] | trim | select(startswith("//"))) as $rule
    ({}; .[$rule] = true)) as $rules
  | (reduce ($graph | split("\n")[] | capture("\"(?<target>[^\"]+)\"\\s*->\\s*\"(?<dep>[^\"]+)\"")) as $edge
      ({}; .[$edge.dep] += [$edge.target])) as $parents
  | [$rules | keys[] as $root
    | {pending: [$root], seen: {}}
    | until(.pending | length == 0;
        .pending as $frontier
        | .pending = []
        | reduce ($frontier[] | $parents[.][]?) as $parent (.;
            if .seen[$parent] then .
            else .seen[$parent] = true | .pending += [$parent]
            end))
    | {label: $root, fanout: ([.seen | keys_unsorted[] | select($rules[.])] | length)}
    | select(.fanout > 0)]
  | sort_by(-.fanout)[:10];

def verify_commands($meta):
  $meta.target as $target
  | {
      Q1: [
        "bazel clean && bazel build \($target) --jobs=1",
        "bazel clean && bazel build \($target) --jobs=\($meta.ncores)",
        "# Compare the two 'Elapsed time' values."
      ],
      Q2: [
        "for j in \($meta.jobs_list | join(" ")); do bazel clean; bazel build \($target) --jobs=$j; done",
        "# Find the first jobs value after which the elapsed time decreases by less than 10%."
      ],
      Q3: [
        "bazel build \($target) --execution_log_json_file=exec.json",
        "# Compare metrics.executionWallTime with metrics.totalTime for each spawn."
      ],
      Q4: [
        "bazel build \($target) --profile=p.json.gz   # Open at https://ui.perfetto.dev and find the Critical Path thread.",
        "bazel query 'somepath(<target>, <suspected-dep>)'",
        "bazel query 'rdeps(\($target), <node>)' | wc -l   # Count the reverse dependencies."
      ],
      Q5: [
        "bazel build \($target)            # Warm the cache.",
        "bazel build \($target) --explain=explain.txt --verbose_explanations",
        "# Read explain.txt for the reasons that actions ran again."
      ]
    };

def report($meta; $rows; $profile; $execution; $fanout; $explain; $noop; $run_dir):
  $meta.ncores as $cores
  | first($rows[] | select(.jobs == 1)) // null
  | .wall as $work
  | .cp as $cp
  | (first($rows[] | select(.jobs == $cores)) // $rows[-1]).wall as $wall
  | ratio($work; $wall) as $observed
  | ratio($wall; $cp) as $headroom
  | ratio($work; $cp) as $available
  | ($rows | knee) as $knee
  | ($explain | split("\n") | map(select(startswith("Executing action")) | trim)) as $reasons
  | verify_commands($meta) as $verify
  | {
      target: $meta.target,
      cores: $cores,
      numbers: {wall_s: $wall, critical_path_s: $cp, total_work_s: $work},
      derived: {
        observed_parallelism: ($observed | rounded(2)),
        headroom_factor: ($headroom | rounded(2)),
        available_parallelism: ($available | rounded(2)),
        sweep_knee_jobs: $knee
      },
      sweep: $rows,
      answers: {
        Q1_using_cores: {
          question: "Are you using the cores you already have?",
          observed_parallelism: ($observed | rounded(2)),
          cores: $cores,
          peak_concurrency: ($profile.peak | select(. != 0) | rounded(1)) // null,
          cores_idle: ($observed != null and $observed < 0.75 * $cores and $headroom > 1.3),
          verify: $verify.Q1
        },
        Q2_more_cores: {
          question: "Would more cores help?",
          available_parallelism: ($available | rounded(2)),
          cores: $cores,
          sweep_knee_jobs: $knee,
          more_cores_help: ($available > $cores * 1.1 and $headroom > 1.3),
          verify: $verify.Q2
        },
        Q3_exec_vs_overhead: {
          question: "Is the slowest work real execution or overhead?",
          execution_share: ($execution.execution_share | rounded(3)),
          execution_s: ($execution.execution_s | rounded(2)),
          overhead_s: ($execution.overhead_s | rounded(2)),
          top_spawns: $execution.top_spawns,
          verify: $verify.Q3
        },
        Q4_critical_path: {
          question: "Are there nodes holding up everything?",
          heaviest_on_path: $profile.actions,
          on_path_count: ([$profile.actions[] | select(.on_critical_path)] | length),
          highest_fanout: $fanout,
          highest_fanout_label: $fanout[0].label,
          highest_fanout_count: $fanout[0].fanout,
          verify: $verify.Q4
        },
        Q5_redo_unchanged: {
          question: "Are you redoing work that never changed?",
          noop_reexecuted_actions: ($reasons | length),
          noop_processes_line: ($noop | split("\n") | map(select(test("\\bprocess(es)?:")))[-1] // "" | trim),
          sample_reasons: $reasons[:5],
          hermetic: ($reasons | length == 0),
          verify: $verify.Q5
        }
      },
      run_dir: $run_dir
    };
