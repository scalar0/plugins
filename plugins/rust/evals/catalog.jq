# Resolve each skill path before comparing the two catalogs.
[.. | strings | select(contains("### Available skills")) | split("\n")[]] as $lines
| if ($lines | length) == 0 then error("Missing skill catalog") else . end
| ($lines | map(capture("^- `(?<key>r[0-9]+)` = `(?<value>[^`]+)`$")) | from_entries) as $roots
| $lines[]
| capture("^- (?<name>\\S+): (?<description>.*) \\(file: (?<path>.+)\\)$")
| (.path | split("/")[0]) as $root
| if $roots[$root] then .path = ($roots[$root] + "/" + (.path | ltrimstr($root + "/"))) else . end
| [.name, .description, .path] | @tsv
