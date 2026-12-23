---
title: "conditional binary operator expected"
description: "Inside [[ ]], Bash expected a comparison such as == or -gt between two values. Often a space or an operator is missing."
category: Syntax errors
keywords: ["conditional binary operator", "[[ syntax error", "unexpected argument to conditional binary operator", "syntax error in conditional expression", "double brackets", "[[: not found"]
related: [syntax/test, syntax/compare-strings, syntax/compare-numbers, errors/missing-bracket, errors/unary-operator-expected]
exercises: [compare-words, compare-numbers]
---

## What it means

A binary operator stands between two values: `==`, `<`, `-gt`. Inside `[[ ]]`, Bash found two words next
to each other and no operator that it knows:

```run
status=open
[[ $status is open ]]
```

```output
-bash: conditional binary operator expected
-bash: syntax error near `is'
```

The second line shows where it stopped. It's a syntax error, so a script ends here: what comes before
has already been run, the `if` with the mistake and everything after it isn't.

## The operator doesn't exist

| To compare | Write |
|---|---|
| Text: the same, different | `==` `!=` |
| Text: with a pattern | `== *.csv` or `=~` with a regular expression |
| Numbers | `-eq` `-ne` `-lt` `-le` `-gt` `-ge` |
| Two conditions | `&&` `\|\|` |

`<=` and `>=` don't work in `[[ ]]`:

```run
stock=5
[[ $stock >= 3 ]] && echo "enough"
```

```output
-bash: syntax error in conditional expression
-bash: syntax error near `3'
```

For numbers, use `-ge`, or `(( ))`, where the usual signs work:

```run
[[ $stock -ge 3 ]] && echo "enough"
(( stock >= 3 )) && echo "enough"
```

```output
enough
enough
```

## A space is missing

`[[`, `]]` and the operator each need a space on both sides:

```run
[[ $status ==open ]] && echo "open"
[[ $status = open ]] && echo "open"
```

```output
-bash: conditional binary operator expected
-bash: syntax error near `==open'
open
```

## A second condition

`-a` and `-o` belong to the old `[ ]`. In `[[ ]]`, they give a similar message:

```run
[[ $status == open -a $stock -gt 3 ]]
```

```output
-bash: syntax error in conditional expression
-bash: syntax error near `-a'
```

```run
[[ $status == open && $stock -gt 3 ]] && echo "sell"
```

```output
sell
```

## unexpected argument to conditional binary operator

The operator is there, but the value after it is missing:

```run
[[ $status == ]]
```

```output
-bash: unexpected argument `]]' to conditional binary operator
-bash: syntax error near `]]'
```

To ask whether a variable is empty, use `-z`, and `-n` for the opposite: `[[ -z $status ]]`. An empty
variable is no problem in `[[ ]]`; quotes around `$status` aren't needed there.

## "[[: not found"

On Debian and Ubuntu, a script that is started with `sh` isn't run by Bash but by a smaller shell, dash,
which has no `[[ ]]`:

```
$ sh check.sh
check.sh: 3: [[: not found
```

Start it with `bash check.sh`, or make `#!/bin/bash` its first line and run it with `./check.sh`.
