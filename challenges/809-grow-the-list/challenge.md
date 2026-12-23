---
id: grow-the-list
title: Grow the list
module: data-in-bash
concept: "Adding items to an array"
introduces: ["+="]
reuses: [arrays, while read, "[ ]", for, quoted variables, echo]
check: state
edit: [photo-check.sh]
---

## Story

New products go online every Thursday, but only with a photo. `~/photo-check.sh` prints those that
don't have one yet. Its output is sent to Ioana's phone, and there the message shows only its first
line until she opens it. That line should tell her how much work is waiting. At the moment it is just
the first product.

## Goal

Change `~/photo-check.sh` so that the number comes first and the products follow:

```
Photos missing: 3
- Clay teapot
- Rug, blue and white
- Bread knife
```

- The products are in `~/new-products.txt`, one per line. The photo of `Clay teapot` would be
  `~/photos/Clay teapot.jpg`. The script knows all this already.
- The products stay in the order of the file.
- If every product has its photo, the only line is `Photos missing: 0`.

Leave the list and the photos as they are. The check tries other lists, too.

## Hint 1

The number has to be printed first, but the script only knows it after the last product. So it can't
print anything inside the loop. It has to remember the names there, and print when the loop is done.

## Hint 2

`missing=()` makes an empty list. `missing+=("$product")` adds one item at its end. The brackets say
"this is an item of a list", and the quotes keep a name with spaces in one piece.

## Hint 3

The script gets three parts:

```sh
missing=()
while IFS= read -r product; do
  if [ ! -f ~/photos/"$product.jpg" ]; then
    missing+=("$product")
  fi
done < ~/new-products.txt
echo "Photos missing: ${#missing[@]}"
```

The third part is a `for` loop over `"${missing[@]}"` that prints each product with `- ` in front.

## Explanation

**`+=`** adds to what a variable already has, where `=` would replace it. For an array, the new items go
between round brackets:

```sh
missing=()                      # empty: 0 items
missing+=("Clay teapot")        # 1 item
missing+=("Bread knife" Rug)    # 3 items
```

This is a pattern you'll meet in many scripts: start with an empty list, collect in a loop, and decide
at the end what to do with everything you have found. Print it, count it, or hand it to a command in
one go: `rm "${old_files[@]}"`.

Each part of `missing+=("$product")` matters. These lines look similar and give no error message:

| Line in the loop | Result after three products |
|---|---|
| `missing=("$product")` | 1 item: only the last product |
| `missing+="$product"` | 1 item: `Clay teapotRug, blue and whiteBread knife` |
| `missing+=($product)` | 8 items: each word is one |
| `missing+=("$product")` | 3 items |

In the second line the brackets are missing, so `+=` works on text and glues each name to the first
item. For text that can be what you want: `line+=", $name"` makes a longer and longer line. For numbers
it isn't. If `count` is 5, `count+=1` makes 51. Counting is still `count=$((count + 1))`.

An empty list is no problem for `for product in "${missing[@]}"`. There are no items, so the loop runs
zero times. Don't forget `missing=()` before the loop, though. If a variable of that name already has a
value, for instance because it was exported in the terminal, your list would begin with it.
