reduce inputs as $event (
  {complete: false, failed: false, commands: []};
  if $event.type == "turn.completed" then .complete = true
  elif $event.type == "turn.failed" then .failed = true
  elif $event.type == "item.completed"
    and $event.item.type == "command_execution"
    and $event.item.exit_code == 0
    and ($event.item.command | contains("SKILL.md"))
  then .commands += [$event.item.command]
  else . end
)
| if .complete and (.failed | not) then .commands[] else error("Incomplete turn") end
