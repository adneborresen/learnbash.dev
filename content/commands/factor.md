---
title: factor
description: Splits whole numbers into their prime factors, which also tells whether a number is prime.
category: Data and calculation
keywords: [prime number, prime factors, is it prime, factorise]
usage: factor [OPTION]... [NUMBER]...
options:
  - flags: ["-h", "--exponents"]
    text: Write repeated factors with an exponent, such as 2^3.
related: [commands/seq, commands/bc, syntax/arithmetic]
exercises: []
---

## Prime factors of a number

```run
factor 1007 60
```

```output
1007: 19 53
60: 2 2 3 5
```

After the colon come the prime numbers that give the number when you multiply them. With `-h`, repeated
ones are written shorter:

```run
factor -h 1024
```

```output
1024: 2^10
```

## Is it a prime number?

Then the only factor is the number itself. Without arguments, `factor` reads numbers from its input. All
prime numbers up to 30:

```run
seq 2 30 | factor | awk 'NF == 2 { print $2 }' | paste -sd ' '
```

```output
2 3 5 7 11 13 17 19 23 29
```

`NF == 2` keeps the lines with only two fields: the number and one factor.

## Usual mistakes

- **`is not a valid positive integer`**: `factor` takes whole numbers from 0 on, without a point or commas.
- **It doesn't come back.** Numbers with two very large factors can take longer than you want to wait.
  Ctrl+C stops it.
