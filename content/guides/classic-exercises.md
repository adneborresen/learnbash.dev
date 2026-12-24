---
title: Classic exercises, with solutions
description: "The small shell programs that every course asks for: factorial, Fibonacci, prime numbers, reversed numbers, star patterns and more, with solutions you can run."
category: Start here
keywords: [shell script programs, shell scripting practice programs, factorial, fibonacci, prime number, armstrong number, even or odd, greatest common divisor, bubble sort, star pattern, multiplication table, sum of digits]
related: [syntax/arithmetic, syntax/for-loop, syntax/while-loop, guides/project-ideas, guides/for-teachers, guides/interview-questions, howto/is-it-a-number]
exercises: [fizzbuzz, leap-year, palindrome, roman-numerals, missing-number, caesar, average-per-shop, tic-tac-toe]
---

These small programs aren't useful by themselves. They train loops, conditions and arithmetic, and nearly every course has them. **Try each
one yourself first**, in the [playground](/playground/), and look at the solution afterwards. There's always more than one.

The solutions are [functions](/syntax/functions/), so you can run them here and call them again with other values. For a script, put the
same lines into a file and use the number that comes with the call, `$1`, or ask for one:

```sh
read -rp "A number: " n
if [[ ! $n =~ ^[0-9]+$ ]]; then
  echo "That isn't a number." >&2
  exit 1
fi
n=$((10#$n))    # 010 is ten. Without this, Bash reads it as octal
```

Without this test, `abc` counts as 0 and the script gives a wrong answer instead of a message. [Is it a
number?](/howto/is-it-a-number/) explains the line. It also refuses negative numbers, for which `factorial` and `digits` would be wrong. Then give the function your number: `factorial "$n"` in
the place of `factorial 5`. With the number from the call, it's `factorial "$1"`.

## Even or odd

`%` is the rest of a division. It's 0 if the number can be divided by 2:

```run
even_or_odd() {
  if (($1 % 2 == 0)); then echo "$1 is even"; else echo "$1 is odd"; fi
}
even_or_odd 14
even_or_odd 7
```

```output
14 is even
7 is odd
```

## The largest of three numbers

Keep the largest so far, and compare it with each of the others. This works with thirty numbers too:

```run
largest() {
  local max=$1 n
  for n in "$@"; do
    if ((n > max)); then max=$n; fi
  done
  echo "$max"
}
largest 17 42 8
largest -5 -2 -9
```

```output
42
-2
```

Beginning with `max=0` is the usual mistake: then the second answer is 0.

## Swap two variables

```run
a=coffee b=tea
old=$a a=$b b=$old
echo "a is $a, b is $b"
```

```output
a is tea, b is coffee
```

## The sum from 1 to n

```run
sum() {
  local n total=0
  for ((n = 1; n <= $1; n++)); do ((total += n)); done
  echo "$total"
}
sum 100
echo $((100 * 101 / 2))
```

```output
5050
5050
```

The second line does it without a loop: n × (n + 1) / 2.

## Multiplication table

```run
for n in {1..5}; do printf '%d x 7 = %2d\n' "$n" $((n * 7)); done
```

```output
1 x 7 =  7
2 x 7 = 14
3 x 7 = 21
4 x 7 = 28
5 x 7 = 35
```

`{1..5}` [can't hold a variable](/howto/loop-up-to-a-variable/). `%2d` puts the numbers below each other. The whole table is a loop in a loop:

```run
for row in {1..4}; do
  for column in {1..9}; do printf '%4d' $((row * column)); done
  echo
done
```

```output
   1   2   3   4   5   6   7   8   9
   2   4   6   8  10  12  14  16  18
   3   6   9  12  15  18  21  24  27
   4   8  12  16  20  24  28  32  36
```

## Factorial

5! is 5 × 4 × 3 × 2 × 1.

```run
factorial() {
  local result=1 n
  for ((n = 2; n <= $1; n++)); do ((result *= n)); done
  echo "$result"
}
factorial 5
factorial 20
factorial 21
```

```output
120
2432902008176640000
-4249290049419214848
```

The last answer is wrong, and Bash doesn't say so. Its numbers end at 9223372036854775807. For larger ones, there's
[`bc`](/commands/bc/):

```run
echo 'n = 1; for (i = 2; i <= 25; i++) n *= i; n' | bc
```

```output
15511210043330985984000000
```

Many textbooks want it with recursion, a function that calls itself. It's shorter, and slower, because each `$( )` starts another shell:

```run
factorial() {
  if (($1 <= 1)); then echo 1; return; fi
  echo $(($1 * $(factorial $(($1 - 1)))))
}
factorial 5
```

```output
120
```

## Fibonacci

Each number is the sum of the two before it:

```run
fibonacci() {
  local a=0 b=1 next i
  for ((i = 0; i < $1; i++)); do
    printf '%d ' "$a"
    next=$((a + b)) a=$b b=$next
  done
  echo
}
fibonacci 12
```

```output
0 1 1 2 3 5 8 13 21 34 55 89
```

From the 94th number on, the results are too large for Bash, and wrong without a message, as with the factorial.

## Prime numbers

A prime number can only be divided by 1 and itself. It's enough to try up to the square root: if 91 had a divisor larger than that, it would
have a smaller one as well.

```run
is_prime() {
  local d
  if (($1 < 2)); then return 1; fi
  for ((d = 2; d * d <= $1; d++)); do
    if (($1 % d == 0)); then return 1; fi
  done
  return 0
}
if is_prime 91; then echo "91 is a prime number"; else echo "91 isn't"; fi
for n in {1..50}; do if is_prime "$n"; then printf '%d ' "$n"; fi; done; echo
```

```output
91 isn't
2 3 5 7 11 13 17 19 23 29 31 37 41 43 47
```

The answer is the [exit status](/syntax/exit-status/), so the function fits behind `if`. In daily life, [`factor 91`](/commands/factor/)
says `91: 7 13`.

## Greatest common divisor

Euclid's way: divide, go on with the rest, until nothing is left.

```run
gcd() {
  local a=$1 b=$2 rest
  while ((b != 0)); do rest=$((a % b)) a=$b b=$rest; done
  echo "${a#-}"
}
gcd 84 36
echo $((84 * 36 / $(gcd 84 36)))
```

```output
12
252
```

The second line is the least common multiple. `${a#-}` leaves out a minus in front, in case one of the numbers was negative.

## Digits: sum, reverse, Armstrong

`n % 10` is the last digit, and `n / 10` cuts it off. With these two, a loop takes a number apart:

```run
digits() {
  local n=$1 sum=0 reversed=0
  while ((n > 0)); do
    ((sum += n % 10, reversed = reversed * 10 + n % 10, n /= 10))
  done
  echo "sum $sum, reversed $reversed"
}
digits 4711
digits 120
```

```output
sum 13, reversed 1174
sum 3, reversed 21
```

The zero at the end of 120 is lost, because 021 as a number is 21. As text it stays: `rev <<< 120` prints `021`.

An Armstrong number is the sum of its digits, each raised to the power of how many there are: 153 = 1³ + 5³ + 3³.

```run
for n in {100..999}; do
  if ((n == (n / 100) ** 3 + (n / 10 % 10) ** 3 + (n % 10) ** 3)); then printf '%d ' "$n"; fi
done; echo
```

```output
153 370 371 407
```

## Count the vowels in a text

Delete everything else, and measure what is left:

```run
text="Learning Bash is easier with examples"
vowels=${text//[^aeiouAEIOU]/}
echo "${#vowels}"
```

```output
13
```

## Triangles of stars

```run
for ((row = 1; row <= 4; row++)); do
  printf '%*s' $((4 - row)) ''
  for ((star = 1; star < row * 2; star++)); do printf '*'; done
  echo
done
```

```output
   *
  ***
 *****
*******
```

`printf '%*s' 3 ''` prints three spaces. Leave the line out, and write `star <= row` in the inner loop: that's the simple
triangle with its right angle on the left.

## Sort without `sort`

Bubble sort goes through the list again and again, and swaps neighbours that stand the wrong way round:

```run
list=(42 7 19 3 25)
for ((end = ${#list[@]} - 1; end > 0; end--)); do
  for ((i = 0; i < end; i++)); do
    if ((list[i] > list[i + 1])); then
      old=${list[i]} list[i]=${list[i + 1]} list[i + 1]=$old
    fi
  done
done
echo "${list[@]}"
```

```output
3 7 19 25 42
```

In a real script: [`sort -n`](/howto/sort-a-list/).

## Now without a solution

These have a page with a story, hidden tests and hints. You write the script, or type in the answer, and the machine tells you whether it's right:

| Exercise | What it trains |
|---|---|
| [Fizz, buzz](/practice/fizzbuzz/) | a loop with three conditions |
| [Leap year](/practice/leap-year/) | conditions in the right order |
| [Forwards and backwards](/practice/palindrome/) | palindromes, with capitals and spaces |
| [Roman numerals](/practice/roman-numerals/) | two lists side by side |
| [The missing number](/practice/missing-number/) | find what isn't there |
| [A secret message](/practice/caesar/) | shift each letter |
| [Guess the number](/challenges/guess-the-number/) | read, compare, repeat |
| [Noughts and crosses](/practice/tic-tac-toe/) | a whole game |

All others are under [Practice](/practice/). When these feel easy, build something that you need: [Project ideas](/guides/project-ideas/).

## Usual mistakes

- **`expr` and `[ $a -gt $b ]` from an old textbook.** They still work. In Bash, `$(( ))` and `(( ))` do the same, are easier to read, and
  need no spaces and backslashes in special places. A script that begins with `#!/bin/sh` needs the old way.
- **`value too great for base`.** The number begins with a zero, such as `08`, and [Bash reads it as octal](/errors/value-too-great-for-base/).
- **`((n++))` ends the script** with `set -e` if `n` was 0: [see here](/guides/strict-mode/).
- **Decimals.** `$((7 / 2))` is 3. For 3.5, use [`bc` or `awk`](/howto/calculate-with-decimals/).
