---
title: Regular expressions, step by step
description: "Learn regular expressions with grep on one small file: any character, lists, repeats, groups, words, then a date and a price built piece by piece."
category: Understand the shell
keywords: [regex tutorial, learn regex, regex for beginners, regular expression examples, regex cheat sheet, grep -E, "grep -P", greedy, back reference, word boundary, date regex, price regex, regex, regular expression]
related: [guides/wildcards-and-regular-expressions, commands/grep, syntax/regex-match, guides/sed-step-by-step, errors/invalid-regular-expression]
exercises: [any-digit, how-many-times, whole-words, rearrange]
setup: |
  cat > notes.txt <<'XSETUPX'
  Order 1042, 2026-03-01: 2 desk lamps, 49.80 EUR
  Order 1043, 2026-03-01: 1 oak desk, 240 EUR
  Order 1044, 2026-03-04: 12 shelves, 1188.00 EUR
  order 1045 is the the same as 1044
  Call Ada, 22 49 80 55, or write to ada@shop.example
  Call Ben, 555-0142, before 17:30, about 1043
  Send 1042 to "12 Mill Lane", not to "7 Hill Road"
  Desks sold out, next delivery 2026-3-9
  Photos: lamp_1042.jpg is missing, lamp-1043.png is blurred
  Paint it grey, gray or green
  XSETUPX
---

A regular expression, or regex for short, describes what a text looks like: "four digits, a dash, two digits". `grep`, `sed`,
`awk`, Bash and most editors understand it. This guide builds such patterns from the first letter up, always on the same file,
somebody's notes in a small shop:

```run
cat notes.txt
```

```output
Order 1042, 2026-03-01: 2 desk lamps, 49.80 EUR
Order 1043, 2026-03-01: 1 oak desk, 240 EUR
Order 1044, 2026-03-04: 12 shelves, 1188.00 EUR
order 1045 is the the same as 1044
Call Ada, 22 49 80 55, or write to ada@shop.example
Call Ben, 555-0142, before 17:30, about 1043
Send 1042 to "12 Mill Lane", not to "7 Hill Road"
Desks sold out, next delivery 2026-3-9
Photos: lamp_1042.jpg is missing, lamp-1043.png is blurred
Paint it grey, gray or green
```

If you know the `*` from `ls *.txt`: that's another language, with some of the same characters.
[Wildcards and regular expressions](/guides/wildcards-and-regular-expressions/) puts the two side by side.

## 1. See what a pattern finds

`grep` prints every line in which the pattern fits somewhere. Two options show **what** it has found there:

```run
grep -E --color 'lamp' notes.txt
grep -oE 'lamp' notes.txt
```

```output
Order 1042, 2026-03-01: 2 desk lamps, 49.80 EUR
Photos: lamp_1042.jpg is missing, lamp-1043.png is blurred
lamp
lamp
lamp
```

- `--color` marks the matches in the line. On many systems, this one too, `grep` does it without being asked.
- `-o` prints only the matches, each on a line of its own. It's the best way to try a pattern, and this guide uses it a lot.
- `-E` ("extended") chooses the newer way to write patterns. Use it always; [step 11](#11-without-e) shows the older one.
- **Single quotes** keep the shell away from the pattern.

You can also type a pattern and a text into the [tester](/regex/). It marks the matches while you type, and says in words what
each part means.

## 2. Text, any character, and the backslash

Most characters stand for themselves. A dot stands for any one character:

```run
grep -oE 'gr.y' notes.txt
grep -oE '49.80' notes.txt
```

```output
grey
gray
49.80
49 80
```

The second one was meant to be a price, and also found a piece of a phone number. A backslash in front takes the meaning
away. Then the dot is a real dot:

```run
grep -oE '49\.80' notes.txt
```

```output
49.80
```

These characters need the backslash when you mean them literally:

```
.  *  +  ?  |  ^  $  (  )  [  {  \
```

A backslash in front of a **letter** does the opposite: it can give the letter a meaning, such as `\b` in step 9.

If nothing in your text should have a meaning, leave the patterns out altogether: `grep -F '49.80'`.

## 3. The start and the end

`^` is the start of the line, `$` its end. They stand for a place, not for a character:

```run
grep -E '^Call' notes.txt
grep -cE 'EUR$' notes.txt
```

```output
Call Ada, 22 49 80 55, or write to ada@shop.example
Call Ben, 555-0142, before 17:30, about 1043
3
```

(`-c` counts the lines.) With both, the pattern has to describe the whole line. `^Call$` finds nothing here, because after
`Call` the line goes on. `^$` finds empty lines.

## 4. One of these

Brackets are a list. They stand for **one** character, which must be in the list. A dash makes a range:

```run
grep -oE 'gr[ea]y' notes.txt
grep -oE '[0-9][0-9]:[0-9][0-9]' notes.txt
```

```output
grey
gray
17:30
```

A `^` at the beginning turns the list round: one character that is **not** in it. Where is 1043 followed by something other
than a comma?

```run
grep -nE '1043[^,]' notes.txt
```

```output
9:Photos: lamp_1042.jpg is missing, lamp-1043.png is blurred
```

Line 6 isn't found, although no comma follows there. It ends after `1043`, and `[^,]` wants a character.

Inside the brackets, other rules apply: `.`, `*`, `+` and `$` are ordinary characters. A real dash goes last (`[0-9-]`), a real `]`
first (`[]x]`).

### Ready-made lists

| Written | One character that is |
|---|---|
| `[[:digit:]]` | a digit, the same as `[0-9]` |
| `[[:alpha:]]` | a letter; with UTF-8, as on this machine, also `é` or `ß` |
| `[[:upper:]]`, `[[:lower:]]` | an upper-case letter, a lower-case one |
| `[[:alnum:]]` | a letter or a digit |
| `[[:space:]]` | a space, a tab or another gap |
| `[[:punct:]]` | a punctuation mark or a sign |

The outer brackets are the list, the inner ones belong to the name. So more can go into the list: `[[:alpha:]_-]`.

```run
grep -oE '[[:upper:]][[:lower:]][[:lower:]],' notes.txt
```

```output
Ada,
Ben,
```

### What about `\d`?

In JavaScript or Python, `\d` is a digit. GNU `grep`, the one on Linux, knows it only with `-P`:

```run
grep -cE '\d' notes.txt
grep -cP '\d' notes.txt
```

```output
grep: warning: stray \ before d
8
9
```

The 8 is the number of lines with the letter `d`. Older versions don't even warn. `sed` and `awk` don't know `\d` either, and in
Bash's `=~` it depends on the system. So get used to `[0-9]`. It works everywhere.

## 5. How often

| Written | The thing in front of it appears |
|---|---|
| `?` | once or not at all |
| `+` | at least once |
| `*` | any number of times, also never |
| `{4}` | four times |
| `{2,4}` | two to four times |
| `{2,}` | at least twice |

```run
grep -oE 'lamps?' notes.txt
grep -oE '[0-9]{4}-[0-9]{1,2}-[0-9]{1,2}' notes.txt
```

```output
lamps
lamp
lamp
2026-03-01
2026-03-01
2026-03-04
2026-3-9
```

These signs belong to **one** thing in front of them: a character, a list, or a group (step 7). In `lamps?`, only the `s` may be missing.

The `*` is satisfied with nothing. That's why it finds more than you'd think:

```run
grep -cE '[0-9]+' notes.txt
grep -cE '[0-9]*' notes.txt
```

```output
9
10
```

There's no digit in the last line. "Any number of digits" fits all the same, because none is a number too.

And `{2,3}` doesn't mean "and no more":

```run
echo 1042 | grep -oE '[0-9]{2,3}'
```

```output
104
```

Three digits were found, and the fourth stands next to them. If nothing may stand next to it, the pattern has to say so. Steps 3 and 9
show how.

## 6. As much as it can

`.*` means "anything". Which addresses are in quotes?

```run
grep -oE '".*"' notes.txt
```

```output
"12 Mill Lane", not to "7 Hill Road"
```

That's one match and not two. All repeats take as much as they can: `.*` runs on to the end of the line, then goes back only as far as
it must, to the last quote. Say instead what may stand in between: anything but a quote.

```run
grep -oE '"[^"]*"' notes.txt
```

```output
"12 Mill Lane"
"7 Hill Road"
```

This works for everything that ends with one certain character: `\([^)]*\)` for parentheses, `<[^>]*>` for a tag, `[^,]*` for a
field up to the comma.

## 7. Groups and "or"

`|` means "or". Parentheses say how far it reaches:

```run
grep -oE 'gr(e|a)y' notes.txt
grep -oE 'gre|ay' notes.txt
```

```output
grey
gray
gre
ay
gre
```

Without them, `|` divides the **whole** pattern: `gre` or `ay`. The usual mistake looks like this: `^Call|Send` means "`Call` at the
start of the line, or `Send` anywhere". What was meant is `^(Call|Send)`.

A group also counts as one thing for `?`, `+` and `{ }`. The first pattern here is a phone number: two digits and a space, three times, then two
digits. The second is the name of a picture:

```run
grep -oE '([0-9]{2} ){3}[0-9]{2}' notes.txt
grep -oE '[a-z]+[_-][0-9]+\.(jpg|png)' notes.txt
```

```output
22 49 80 55
lamp_1042.jpg
lamp-1043.png
```

## 8. The same again

`\1` stands for the text that the first group has found, `\2` for the second. So a pattern can find something twice without knowing what it
is. Somebody wrote `the the`. Are there more such mistakes?

```run
grep -noE '([a-z]+) \1' notes.txt
```

```output
4:the the
7:t t
8:s s
```

`-n` shows the number of the line. The first one is right. The other two are the end of a word and the beginning of the next: `not to`,
`Desks sold`. The pattern doesn't know yet what a word is.

`grep` and `sed` know `\1` in a pattern. `awk` doesn't, and in Bash's `=~` it depends on the system.

## 9. Whole words

`\b` is the edge of a word. Like `^` and `$`, it's a place and not a character:

```run
grep -noE '\b([a-z]+) \1\b' notes.txt
```

```output
4:the the
```

`\<` is only the beginning of a word, `\>` only its end. And `grep -w` puts an edge on both sides of the whole pattern:

```run
grep -oE '\<lamp[^ ]*' notes.txt
grep -ow 'lamp' notes.txt
```

```output
lamps,
lamp_1042.jpg
lamp-1043.png
lamp
```

`-w` found only one of the three. `lamps` is another word, and so is `lamp_1042`: a word consists of letters, digits and **underscores**. A
dash ends it, so `lamp-1043` counts.

`\w` is one such character, the same as `[[:alnum:]_]`.

## 10. Upper and lower case

Patterns distinguish them. For a single letter, use a list. For all of them, use an option:

```run
grep -cE '^Order' notes.txt
grep -cE '^[Oo]rder' notes.txt
grep -ciE '^order' notes.txt
```

```output
3
4
4
```

In `sed`, it's an `I` after the last slash: `s/order/invoice/I`. In Bash, `shopt -s nocasematch` does it for `=~`, `==` and `case`,
until you switch it off with `shopt -u`.

## 11. Without `-E`

`grep` and `sed` without `-E` read an older form. There, some signs are ordinary characters, and get their meaning only **with** a
backslash:

| With `-E` | Without |
|---|---|
| `[0-9]{4}` | `[0-9]\{4\}` |
| `(the) \1` | `\(the\) \1` |
| `lamps?` | `lamps\?` |
| `[0-9]+` | `[0-9]\+`, or `[0-9][0-9]*` |
| `\(old\)` for real parentheses | `(old)` |

The "or" is `\|` there. `\?`, `\+` and `\|` are an extra of the GNU versions, which a Mac's `sed` doesn't have. All the rest is the same in
both: `.`, `*`, `^`, `$`, `[ ]`, `\1`, `\b`.

When you forget the `-E`, there's no message. `grep` looks for the text `{4}`, and finds nothing:

```run
grep -c '[0-9]{4}' notes.txt
grep -c '[0-9]\{4\}' notes.txt
```

```output
0
8
```

`awk` and Bash's `[[ =~ ]]` read the form with `-E`. So does the old command `egrep`; newer versions of it print a warning that you should
write `grep -E`.

## 12. A real pattern: a date

Those were the parts. To put them together, begin with a list of what the pattern should find, and above all what it should **not** find:

```run
cat > dates.txt <<'END'
2026-03-01
2026-12-31
2026-3-9
2026-13-45
12026-03-01
2026-02-31
END
```

First only the form, four digits, two and two:

```run
grep -E '[0-9]{4}-[0-9]{2}-[0-9]{2}' dates.txt
```

```output
2026-03-01
2026-12-31
2026-13-45
12026-03-01
2026-02-31
```

`2026-3-9` is gone. `12026-03-01` is there because the pattern fits its end. So nothing may stand in front or behind:

```run
grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' dates.txt
```

```output
2026-03-01
2026-12-31
2026-13-45
2026-02-31
```

There's no month 13. A month is `0` and 1 to 9, or `1` and 0 to 2. A day is `0` and 1 to 9, or `1` or `2` and any digit, or `3` and 0 or 1.
In a variable, the pattern can be put together from pieces with names:

```run
month='(0[1-9]|1[0-2])'
day='(0[1-9]|[12][0-9]|3[01])'
grep -E "^[0-9]{4}-$month-$day\$" dates.txt
```

```output
2026-03-01
2026-12-31
2026-02-31
```

(Here the pattern is in double quotes, so that the variables are filled in. The last `$` needs a backslash to reach `grep`.)

`-v` shows the other side, everything that was turned down. Look at that list just as carefully:

```run
grep -vE "^[0-9]{4}-$month-$day\$" dates.txt
```

```output
2026-3-9
2026-13-45
12026-03-01
```

One wrong date is still among those that were found: 31 February. A pattern knows what a date looks like, but has no calendar. This is
where you stop, and ask a program that has one, on Linux `date -d`:

```run
date -d 2026-02-31
```

```output
date: invalid date ‘2026-02-31’
```

To find dates in the middle of a text, write `\b` instead of `^` and `$`.

## 13. A price, with or without cents

Again the list first. The first two are right, the others aren't:

```run
cat > prices.txt <<'END'
240 EUR
49.80 EUR
49.8 EUR
1,188.00 EUR
.80 EUR
EUR 240
END
grep -oE '[0-9]+ EUR' prices.txt
```

```output
240 EUR
80 EUR
8 EUR
00 EUR
80 EUR
```

The pattern is too loose, and prints prices that aren't in the file: 49.80 has become 80. The cents are missing: a real dot and two
digits. They're optional together, so they go into a group with a `?`:

```run
grep -oE '[0-9]+(\.[0-9]{2})? EUR' prices.txt
```

```output
240 EUR
49.80 EUR
8 EUR
188.00 EUR
80 EUR
```

The first two are right now. The other three are pieces of something longer. If the price is alone on its line, `^` and `$` are enough:

```run
grep -E '^[0-9]+(\.[0-9]{2})? EUR$' prices.txt
```

```output
240 EUR
49.80 EUR
```

In the middle of a text, a `\b` in front isn't enough. A dot ends a word too, so the `80` of `.80` would still count. Say what may stand in
front: the start of the line, or something that can't belong to a number.

```run
grep -oE '(^|[^0-9.,])[0-9]+(\.[0-9]{2})? EUR' prices.txt notes.txt
```

```output
prices.txt:240 EUR
prices.txt:49.80 EUR
notes.txt: 49.80 EUR
notes.txt: 240 EUR
notes.txt: 1188.00 EUR
```

With several files, `grep` writes the name of the file in front; `-h` leaves it out. The space after the colon belongs to the match, because
`[^0-9.,]` has found it. Step 16 has a way without.

## 14. Check input in a script

`[[ text =~ pattern ]]` reads patterns as `grep -E` does. Afterwards, `BASH_REMATCH` holds the whole match in number 0, and the groups from 1
on, counted by their opening parentheses:

```run
cat > delivery.sh <<'END'
#!/bin/bash
# Usage: delivery.sh YYYY-MM-DD
pattern='^([0-9]{4})-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$'
if [[ ! $1 =~ $pattern ]]; then
  echo "Please write the date like 2026-03-01, not '$1'." >&2
  exit 1
fi
echo "Delivery on day ${BASH_REMATCH[3]} of month ${BASH_REMATCH[2]}"
END
bash delivery.sh 2026-03-09
bash delivery.sh 9.3.2026
```

```output
Delivery on day 09 of month 03
Please write the date like 2026-03-01, not '9.3.2026'.
```

- **`^` and `$` belong to every check.** Without them, `rm 2026-03-09` would be a valid date.
- The pattern stands in a variable, in single quotes. After `=~`, the variable has **no** quotes, or Bash looks for exactly these characters.

More about it on the page about [`=~`](/syntax/regex-match/).

## 15. Replace

`sed -E` uses the same patterns. In the new text, `\1` is again what the first group has found. So the parts can change places:

```run
sed -nE 's/([0-9]{4})-([0-9]{2})-([0-9]{2})/\3.\2.\1/p' notes.txt
```

```output
Order 1042, 01.03.2026: 2 desk lamps, 49.80 EUR
Order 1043, 01.03.2026: 1 oak desk, 240 EUR
Order 1044, 04.03.2026: 12 shelves, 1188.00 EUR
```

`-n` and `p` show only the lines that have changed. Try the pattern with `grep -oE` first, and put it into `sed` when it finds the right
things. In the new text, only `\1` to `\9`, `&` (the whole match), the backslash and the `/` that ends it are special; a dot is a
dot. [sed, step by step](/guides/sed-step-by-step/) goes on from here.

## 16. More signs with `-P`

`grep -P` reads the patterns of the language Perl. They can do more, and are close to those of JavaScript and Python:

```run
grep -oP '".*?"' notes.txt
grep -oP 'Order \K\d+' notes.txt
grep -oP '[\d.]+(?= EUR)' notes.txt
```

```output
"12 Mill Lane"
"7 Hill Road"
1042
1043
1044
49.80
240
1188.00
```

| Written | Means |
|---|---|
| `\d`, `\s` | a digit, a gap |
| `.*?`, `.+?` | as **little** as possible |
| `\K` | forget what was found up to here; only the rest is the match |
| `(?=…)`, `(?!…)` | here must follow …, here must not follow … |
| `(?<=…)`, `(?<!…)` | in front of this must stand …, must not stand … |

The last two rows look, but take nothing into the match. So the price from step 13 comes without the space:

```run
grep -ohP '(?<![\d.,])\d+(\.\d{2})? EUR' prices.txt notes.txt
```

```output
240 EUR
49.80 EUR
49.80 EUR
240 EUR
1188.00 EUR
```

It's an extra of GNU `grep`. The one on a Mac doesn't have `-P`, nor do `sed`, `awk` and `[[ =~ ]]` anywhere. For a script that others will
use, stay with `-E`: `[^"]*` does the work of `.*?`, and a group in `sed` that of `\K`.

## When a pattern is the wrong tool

- **HTML.** A tag may go over two lines, its attributes may come in another order. There are
  [programs that read pages](/howto/text-out-of-html/).
- **JSON.** Use [`jq`](/commands/jq/). For **CSV with quotes**, see [Read CSV and JSON](/guides/read-csv-and-json/).
- **Things inside things**, such as parentheses in parentheses. A pattern can't count how many are open.
- **E-mail addresses, "correctly".** The rules allow far more than anybody expects, and a perfect pattern still can't tell whether the address
  exists. Check for `^[^@ ]+@[^@ ]+$` and send a message. To collect addresses from a text, a
  [rough pattern](/howto/email-addresses-out-of-a-text/) is good enough.
- **Is a number between 5 and 120?** Check with `^[0-9]{1,3}$` that it's a number, then calculate: `(( 10#$n >= 5 && 10#$n <= 120 ))`. The
  `10#` is for input such as `08`, which Bash otherwise [refuses](/errors/value-too-great-for-base/).
- **A fixed text.** `grep -F` finds it as it is, and `[[ $name == *.csv ]]` needs no pattern of this kind.

A pattern that has become longer than a line is a sign, too. Two `grep` one after the other are easier to read. Where does 1043 appear,
apart from the order itself?

```run
grep 1043 notes.txt | grep -v '^Order'
```

```output
Call Ben, 555-0142, before 17:30, about 1043
Photos: lamp_1042.jpg is missing, lamp-1043.png is blurred
```

## All signs

| Sign | Means |
|---|---|
| `.` | any one character |
| `\.` | a real dot; the same for the other signs |
| `^`, `$` | the start and the end of the line |
| `[abc]`, `[a-z]`, `[^abc]` | one of these, one from this range, one that isn't in the list |
| `[[:digit:]]`, `[[:space:]]` | a digit, a gap |
| `?`, `+`, `*` | at most once, at least once, any number of times |
| `{4}`, `{2,4}`, `{2,}` | four times, two to four, at least two |
| `( )` | a group |
| `(a\|b)` | one or the other |
| `\1`, `\2` | the same text as in the first group, in the second |
| `\b`, `\<`, `\>` | the edge of a word, its beginning, its end |
| `\w` | a letter, a digit or `_` |

The last two rows are extras, too. `grep` and `sed` on Linux have them, and Bash if the pattern comes from a variable. The Bash on a Mac doesn't.
In GNU `awk`, `\<` and `\>` work, but `\b` doesn't.

## If it doesn't find what you expect

- **Nothing at all.** Make the pattern shorter from the right until it finds something. The piece you took away last is the wrong one.
- **Nothing, with `+`, `|` or `{ }` in it.** The `-E` is missing.
- **Too much.** There's a `.*` that goes too far, a dot without a backslash, or `^` and `$` are missing.
- **Every line.** The whole pattern can be satisfied with nothing, such as `[0-9]*`.
- **`$` doesn't fit, although the line ends there.** There's a space at the end, or the file has
  [Windows line endings](/howto/windows-line-endings/). `sed -n l FILE` shows both.
- **It works on a website and not here.** The site tests for JavaScript. The [tester of this site](/regex/) reads patterns as `grep`, `sed` and
  Bash do.
- **`Unmatched [`, `Invalid range end` and other messages** are on [a page of their own](/errors/invalid-regular-expression/).
