---
title: How do I join a list with commas?
description: Turn a Bash array or the lines of a file into one text with a comma or any other separator between the parts.
category: Text and variables
keywords: [join array, array to string, comma separated list, implode, concatenate elements, join lines, separator between elements, "IFS join"]
related: [syntax/arrays, commands/paste, commands/printf, howto/split-text-at-a-comma, howto/loop-over-a-list]
setup: |
  printf 'Oslo\nLeeds\nSan José\n' > cities.txt
---

```sh
joined=$(IFS=,; echo "${items[*]}")
```

`"${items[*]}"`, with a star and in quotes, makes one text of all elements. The first character of `IFS`
goes between them. Inside `$( )` the change of `IFS` has no effect on the rest of the script.

```run
items=(lamp "desk lamp" rug)
joined=$(IFS=,; echo "${items[*]}")
echo "$joined"
```

```output
lamp,desk lamp,rug
```

## A comma and a space

`IFS` only gives one character. For a longer separator, let `printf` add it after every element, and cut off the
last one:

```run
printf -v joined '%s, ' "${items[@]}"
echo "${joined%, }"
```

```output
lamp, desk lamp, rug
```

`printf` uses its format again for each element, and `-v joined` stores the result in the variable instead of
printing it. In the same way, you can put something around each element:

```run
printf -v joined '"%s" or ' "${items[@]}"
echo "${joined% or }"
```

```output
"lamp" or "desk lamp" or "rug"
```

## The lines of a file or of a command

`paste -s` joins lines, and `-d` names the separator:

```run
paste -sd , cities.txt
sort cities.txt | paste -sd , -
```

```output
Oslo,Leeds,San José
Leeds,Oslo,San José
```

The `-` at the end stands for the output of the pipe. A Mac insists on it, GNU `paste` doesn't.

## Usual mistakes

- **`IFS=', '`** still gives commas without a space. Only the first character counts.
- **`paste -sd ', '`** takes the characters in turns, first a comma, then a space: `Oslo,Leeds San José`.
- **`"${items[@]}"`**, with `@`, keeps the elements apart, and `echo` puts spaces between them.
- **An empty list** with `printf` gives one lonely separator, because the format is used at least once. The `%, `
  removes it here, but not what you put around the element. Check `(( ${#items[@]} ))` first.
- **Commas inside the elements.** Nobody can tell them from the separators later. For data that a program will read,
  see [CSV and JSON](/guides/read-csv-and-json/).
