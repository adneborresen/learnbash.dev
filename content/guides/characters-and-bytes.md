---
title: "Characters and bytes: ASCII, UTF-8 and invisible signs"
description: "Why ü turns into Ã¼, why a copied command isn't found, what a BOM is, and how to see and repair signs that you can't see. With the ASCII table."
category: Understand the shell
keywords: [ascii table, utf-8, unicode, character encoding, mojibake, smart quotes, non-breaking space, byte order mark, bom, invisible characters, character code, utf8]
related: [commands/iconv, commands/xxd, commands/dos2unix, howto/type-special-characters, syntax/ansi-c-quoting, howto/windows-line-endings, errors/cannot-change-locale, commands/tr]
exercises: []
setup: |
  printf 'echo “The shop is open”\nls\302\240-l\n' > copied.sh
  printf 'echo "The shop is closed"\n' > closed.sh
  printf '\357\273\277id,name\n1,Ada\n2,Leo\n' > people.csv
  printf 'Müller\nMiller\n' > names.txt
---

| What you see | What it is | What helps |
|---|---|---|
| `Ã¼`, `â€™` | UTF-8 that something read as an older encoding | [Tell the program, or convert back](/commands/iconv/#usual-mistakes) |
| `�` | A byte that isn't valid UTF-8 | [`iconv`](/commands/iconv/) from the old encoding |
| `command not found` for a command that exists | An [invisible sign](#signs-that-you-cant-see) from a web page | Find it with `cat -A` |
| Quotes appear in the output: `“hello”` | Curly quotes from a word processor | [Replace them](#signs-that-you-cant-see) |
| The first column of a CSV file isn't found | A [BOM](#a-mark-at-the-beginning-the-bom) before its name | `sed -i '1s/^\xEF\xBB\xBF//' FILE` |
| `^M`, or `\r` in a message | Windows line endings | [`dos2unix`](/commands/dos2unix/) |

## A character is one byte, or more

A computer stores numbers from 0 to 255, called bytes. Which number means which letter is an agreement, an *encoding*. Today it's nearly
always UTF-8. [`xxd`](/commands/xxd/) shows the numbers, written in [hexadecimal](/howto/hexadecimal-and-binary/):

```run
printf 'Aü€😀' | xxd -g 1
```

```output
00000000: 41 c3 bc e2 82 ac f0 9f 98 80                    A.........
```

`A` is one byte, `ü` two, `€` three, and the smiley four. English letters, digits and the signs of the shell have one byte each. Their
numbers come from ASCII, an agreement from the 1960s, and they're the same in nearly every encoding. That's why a script in plain
English works everywhere, and trouble begins with the first `ü`.

So "how long is it?" has two answers:

```run
text='Aü€😀'
echo "${#text} characters"
printf '%s' "$text" | wc -c
```

```output
4 characters
10
```

`${#text}` and `wc -m` count characters, `wc -c` counts bytes. The size that `ls -l` shows is in bytes too.

## The ASCII table

```run
for ((i = 32; i < 127; i++)); do
  printf -v octal '%03o' "$i"
  printf "%5d \\$octal" "$i"
  if ((i % 12 == 7)); then echo; fi
done; echo
```

```output
   32     33 !   34 "   35 #   36 $   37 %   38 &   39 '   40 (   41 )   42 *   43 +
   44 ,   45 -   46 .   47 /   48 0   49 1   50 2   51 3   52 4   53 5   54 6   55 7
   56 8   57 9   58 :   59 ;   60 <   61 =   62 >   63 ?   64 @   65 A   66 B   67 C
   68 D   69 E   70 F   71 G   72 H   73 I   74 J   75 K   76 L   77 M   78 N   79 O
   80 P   81 Q   82 R   83 S   84 T   85 U   86 V   87 W   88 X   89 Y   90 Z   91 [
   92 \   93 ]   94 ^   95 _   96 `   97 a   98 b   99 c  100 d  101 e  102 f  103 g
  104 h  105 i  106 j  107 k  108 l  109 m  110 n  111 o  112 p  113 q  114 r  115 s
  116 t  117 u  118 v  119 w  120 x  121 y  122 z  123 {  124 |  125 }  126 ~
```

32 is the space. A small letter is always 32 more than its capital: `A` is 65, `a` is 97.

The numbers below 32 aren't letters. They steer the terminal, and the key Ctrl types them: Ctrl+A is 1, Ctrl+B is 2, up to Ctrl+Z, 26.
These are the ones that you'll meet:

| Number | Hex | Bash writes | `cat -A` shows | Key | What it is |
|---|---|---|---|---|---|
| 0 | `00` | `\0` | `^@` | | Nothing. Bash [can't keep it in a variable](/errors/null-byte/) |
| 3 | `03` | `\x03` | `^C` | Ctrl+C | Stops the program |
| 4 | `04` | `\x04` | `^D` | Ctrl+D | End of the input |
| 7 | `07` | `\a` | `^G` | Ctrl+G | The bell |
| 9 | `09` | `\t` | `^I` | Tab | Tab |
| 10 | `0a` | `\n` | `$` | Ctrl+J | New line |
| 13 | `0d` | `\r` | `^M` | Enter | Back to the start of the line |
| 27 | `1b` | `\e` | `^[` | Esc | Begins [colours](/howto/print-in-colour/) and arrow keys |
| 127 | `7f` | `\x7f` | `^?` | Backspace | Deletes |

## From the character to the number, and back

A quote before the character makes `printf` print its number:

```run
printf '%d\n' "'A" "'€"
printf 'U+%04X\n' "'€"
```

```output
65
8364
U+20AC
```

U+20AC is the name of the sign in Unicode, the list of all characters in the world. With this name, you can write it on any keyboard,
in `printf` and in [`$'…'`](/syntax/ansi-c-quoting/):

```run
printf '\u20ac \U1F600 \x41\n'
price=$'5 \u20ac'
echo "$price"
```

```output
€ 😀 A
5 €
```

`\u` takes four digits, `\U` up to eight. `\x` is a single byte, not a character of Unicode. The old Bash 3.2 of a Mac knows only `\x`.

## Signs that you can't see

Web pages, chats and word processors change text to make it look better. Bash takes the results for ordinary letters. This script was
copied from a web page, and looks right:

```run
cat copied.sh
bash copied.sh
```

```output
echo “The shop is open”
ls -l
“The shop is open”
copied.sh: line 2: ls -l: command not found
```

The first line prints its quotes, because they're curly. The second one looks for a program called `ls -l`, because between the two
words is a *non-breaking space*, which isn't a space for Bash. `cat -A` shows everything outside ASCII as `M-` and something:

```run
cat -A copied.sh
```

```output
echo M-bM-^@M-^\The shop is openM-bM-^@M-^]$
lsM-BM- -l$
```

To find such lines in all your scripts, search for what is not ASCII (`-P` needs the GNU version of `grep`, which Linux has):

```run
grep -nP '[^\x00-\x7F]' *.sh
```

```output
copied.sh:1:echo “The shop is open”
copied.sh:2:ls -l
```

And repair them:

```run
sed -i "s/“\|”/\"/g; s/‘\|’/'/g; s/\xC2\xA0/ /g" copied.sh
bash -n copied.sh && head -n 1 copied.sh
```

```output
echo "The shop is open"
```

`\|` means "or". (`[“”]` would be shorter, but without a UTF-8 language setting, `sed` takes it for single bytes and damages other characters.)
`\xC2\xA0` is the non-breaking space. Two more that hide well: `\xE2\x80\x8B`, a space without any width, and the long dash `–`, where
an option needs a `-`.

## A mark at the beginning: the BOM

Some Windows programs begin a file with three invisible bytes that say "this is UTF-8", the *byte order mark*. For everybody else, they
belong to the first word:

```run
awk -F , '$1 == "id"' people.csv | wc -l
head -c 5 people.csv | xxd -g 1
sed -i '1s/^\xEF\xBB\xBF//' people.csv
awk -F , '$1 == "id"' people.csv
```

```output
0
00000000: ef bb bf 69 64                                   ...id
id,name
```

In a script, the mark stands before `#!`, so [the first line doesn't work](/errors/bad-interpreter/).

## Some commands count bytes

Most programs know UTF-8. These don't, and it shows with the first letter outside ASCII:

```run
printf 'Müller\n' | tr 'ü' 'u'
printf 'Müller\n' | tr a-z A-Z
printf '%-8s|\n' Müller Miller
```

```output
Muuller
MüLLER
Müller |
Miller  |
```

- **`tr`** replaces each of the two bytes. Use `sed 's/ü/u/'`, and for capitals `"${name^^}"` or `sed 's/.*/\U&/'`.
- **`printf` with a width** counts bytes, so the columns are crooked. [`column -t`](/commands/column/) makes straight ones.
- **`cut -c`** counts bytes in the usual GNU version, and cuts a letter in half. (In Ubuntu 26.04, it counts characters.) Use
  `"${name:0:2}"` or `sed`.

Programs learn from the variable `LANG` which encoding you use. If it's empty or `C`, as in some containers and in
[`cron`](/guides/cron/), they treat every byte as a character: `${#name}` is suddenly larger. `export LANG=C.UTF-8` in the script makes
it the same everywhere. (This small machine always uses UTF-8.)

## Usual mistakes

- **Two names look the same, but aren't equal.** `é` can be one sign, or an `e` and an accent after it. Files that come from a Mac often
  have the second kind. `echo "$name" | xxd` shows the difference: `c3 a9` or `65 cc 81`. `uconv -x nfc` (package `icu-devtools` on
  Ubuntu) turns the second into the first.
- **Converted twice.** The file was UTF-8 already. Look at the bytes before you use [`iconv`](/commands/iconv/), not after.
- **`grep` says `binary file matches`.** There's a byte 0, or something that isn't valid UTF-8. `grep -a` searches anyway.
- **An empty square instead of a sign.** The file is right. The font of your terminal doesn't have it.
