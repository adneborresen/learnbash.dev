---
id: merge-configs
title: Merge two settings files
kind: script
level: Hard
topics: [arrays, loops, text]
check: state
edit: [merge.sh]
---

## Task

The shop's program comes with a file of standard settings, full of helpful comments. Every server
has a short file with the few settings that are different there. Write `~/merge.sh`, so that
`./merge.sh FIRST SECOND` prints both as one, with the **second file winning**. If this is the first
file:

```
# Network
port=80
host=localhost
```

and this the second:

```
host=web01
debug=on
```

then the script prints

```
# Network
port=80
host=web01
debug=on
```

- Every line of the first file stays in its place: settings, comments and empty lines. If the second
  file has the same setting, the line gets the value from there.
- Settings that only the second file has come at the end, in the order of the second file. Its
  comments and empty lines are left out.
- The result goes to the normal output. Both files stay as they are.
- If a file can't be read or is missing on the command line, there is a message on the error output,
  nothing on the normal output, and exit status 1.

**The format:** a setting is a line `NAME=VALUE`, without spaces around the `=`. The name consists
of letters, digits, `_` and `.`, and the value is everything after the **first** `=`: it can contain
spaces, `=`, `&`, `\` or nothing at all. A line that begins with `#` is a comment, even if it looks
like a setting (`#port=80`). No name appears twice in the same file.

## Hint 1

Read the second file first and remember its settings. Then go through the first file line by line
and print each line, or its replacement. What is left over at the end? You need to know which
settings you have used already, and in what order the second file had them.

## Hint 2

Use an associative array for the values, `value[$name]`, and an ordinary one for the order,
`order+=("$name")`. `${line%%=*}` is the name and `${line#*=}` the value. An empty value is a value
too: `[[ -v value[$name] ]]` asks whether there is an entry at all. Once a setting is printed,
`unset "value[$name]"` marks it as done.

## Explanation

```sh
declare -A value
order=()
while IFS= read -r line || [ -n "$line" ]; do
  [[ $line == *=* && $line != "#"* ]] || continue
  name=${line%%=*}
  order+=("$name")
  value[$name]=${line#*=}
done < "$2"

while IFS= read -r line || [ -n "$line" ]; do
  name=${line%%=*}
  if [[ $line == *=* && $line != "#"* && -v value[$name] ]]; then
    line=$name=${value[$name]}
    unset "value[$name]"
  fi
  printf '%s\n' "$line"
done < "$1"

for name in "${order[@]}"; do
  if [[ -v value[$name] ]]; then printf '%s\n' "$name=${value[$name]}"; fi
done
```

The associative array answers "is there a new value for this name?" at once, but it doesn't remember
any order. That's why there is a second, ordinary list.

`%%=*` removes the longest piece from the back that begins with `=`, so the name ends at the first
`=`. `#*=` removes the shortest piece from the front up to an `=`, so the value begins right after
it. With this pair, an `=` inside the value does no harm.

Three things are easily missed:

- **Empty values.** `title=` in the second file means "no title here". A test like
  `[ -n "${value[$name]}" ]` treats this as "not there" and keeps the old title.
- **The last line.** If a file doesn't end with a newline, `read` reports failure for its last line,
  although the variable has the text. `|| [ -n "$line" ]` saves that line.
- **Special characters.** A solution that calls `sed "s/^$name=.*/$name=$new/"` for each setting
  breaks as soon as a value contains `/`, `&` or `\`, because `sed` gives them a meaning. Bash
  copies a value as it is.

In `awk`, arrays with names are the normal kind, and the same idea is shorter:

```sh
awk '
  /^#/ || !/=/ { if (phase == 2) print; next }
  { name = value = $0; sub(/=.*/, "", name); sub(/[^=]*=/, "", value) }
  phase == 1 { new[name] = value; order[++n] = name; next }
  name in new { print name "=" new[name]; delete new[name]; next }
  { print }
  END { for (i = 1; i <= n; i++) if (order[i] in new) print order[i] "=" new[order[i]] }
' phase=1 "$2" phase=2 "$1"
```

`phase=1` between the file names isn't a file: `awk` sets the variable at that moment, before it
opens the next file. You will often see `NR == FNR` for "this is the first file" instead. It goes
wrong if that file is empty.
