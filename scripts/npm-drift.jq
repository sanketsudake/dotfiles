# Manifest lines are names or exact pins. A scope's leading @ is part of its name.
($manifest | split("\n") | map(gsub("^\\s+|\\s+$"; "")
  | select(length > 0 and (startswith("#") | not))
  | capture("^(?<name>@?[^@]+)(@(?<version>.+))?$")
  | {key: .name, value: .version}) | from_entries) as $want
| (.dependencies | if type == "object" then del(.npm) else error("missing dependencies") end) as $have
| (($want | keys[]) as $name
| if ($have | has($name) | not) then "missing \($name)"
  elif $want[$name] and $want[$name] != $have[$name].version then
    "\($name) expected \($want[$name]), installed \($have[$name].version)"
  else empty end),
  ((($have | keys) - ($want | keys))[] | "extra \(.)")
