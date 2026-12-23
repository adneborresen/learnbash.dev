---
title: How do I join, split or search PDF files?
description: "Join PDF files, copy, leave out or turn pages, search many PDFs for a word, turn pages into pictures and back, and make a large PDF smaller, all without uploading them."
category: Files and folders
keywords: [merge pdf, combine pdf, split pdf, qpdf, pdftotext, pdfgrep, compress pdf, pdf to jpg, jpg to pdf, remove pdf password, rotate pdf, ocr]
related: [howto/convert-pictures, howto/find-files-with-a-text, guides/safe-loops-over-files, commands/strings, howto/convert-audio-and-video, howto/protect-a-file-with-a-password]
exercises: []
---

```sh
# Join: these files, in this order, into all.pdf
qpdf --empty --pages invoice-1041.pdf invoice-1042.pdf -- all.pdf
# Copy pages 2 to 4 into a new file
qpdf catalogue.pdf --pages . 2-4 -- part.pdf
# Which PDFs contain this word?
pdfgrep -rin lamp .
```

You need three small packages: `sudo apt install qpdf poppler-utils pdfgrep`. Nothing leaves your computer, which matters for contracts and
invoices: a website that joins PDFs gets to read them.

(None of these programs is on this site's practice machine. We ran the examples on Ubuntu 24.04 and 26.04.)

## Join

`--empty` starts with nothing, `--pages` lists the files, and `--` ends the list. After it comes the name of the result. A star works
too. It takes the files in alphabetical order, so `invoice-10.pdf` comes before `invoice-9.pdf`:

```sh
mkdir -p joined
qpdf --empty --pages *.pdf -- joined/all.pdf
```

Put the result into another folder. Otherwise it's one of the `*.pdf` files the next time, and every page is in there twice.

**`qpdf` doesn't ask before it replaces a file.** If there's already one with the name of the result, it's overwritten, even if it's one
of those that you join. So choose a new name.

`pdfunite`, which many instructions recommend, is worse: it writes into the *last* name. With only two names,
`pdfunite invoice-1041.pdf invoice-1042.pdf` replaces your invoice 1042 by a copy of 1041, without a message.

## Choose, split and turn pages

| Command | Result |
|---|---|
| `qpdf --show-npages catalogue.pdf` | How many pages there are |
| `qpdf catalogue.pdf --pages . 1,3,z -- some.pdf` | Pages 1, 3 and the last one. The dot means "the same file" |
| `qpdf --split-pages catalogue.pdf page-%d.pdf` | A file for every page: `page-1.pdf`, `page-2.pdf` … With ten pages or more, `page-01.pdf` |
| `qpdf --split-pages=2 catalogue.pdf two-%d.pdf` | Two pages in each file: `two-1-2.pdf`, `two-3-4.pdf` … |
| `qpdf catalogue.pdf --rotate=+90:2 -- turned.pdf` | Turns page 2 to the right. Without `:2`, all pages |

To leave a page out, name all the others: `1-3,5-z`. The original stays as it is.

## Search

`pdfgrep` works like [`grep`](/commands/grep/). `-n` shows the page, `-i` ignores upper and lower case, `-r` goes through folders:

```
$ pdfgrep -n Lamp invoice*.pdf
invoice-1041.pdf:1:Lamp 40.00
invoice-1042.pdf:1:Lamp 40.00
```

`pdftotext` takes all of the text out. The `-` prints it instead of writing a file, so you can use it in a pipe. This loop prints
the names of the files that have the word in them:

```sh
for file in *.pdf; do
  if pdftotext "$file" - | grep -q Lamp; then echo "$file"; fi
done
```

`-layout` keeps columns side by side, which helps with tables and bank statements: `pdftotext -layout statement.pdf`.

**No text at all?** Then the PDF is a scan: only pictures of pages. `ocrmypdf` recognises the letters and puts them behind the picture,
so that you can search and copy. For other languages than English, install their package too, for example `tesseract-ocr-deu` for
German:

```sh
sudo apt install ocrmypdf
ocrmypdf scan.pdf searchable.pdf
```

## Pictures out of it, pictures into it

```sh
pdftoppm -r 150 -jpeg catalogue.pdf page     # every page as a picture: page-1.jpg …
pdfimages -all photos.pdf picture            # only the pictures inside, as they were saved
img2pdf -S A4 *.jpg -o photos.pdf            # pictures into a PDF, one on each page
```

`-r 150` is the number of dots per inch: 150 is good for the screen, 300 for printing. `img2pdf` is a package of its own. It puts JPEG
pictures into the file without changing them, so nothing gets worse.

`convert *.jpg photos.pdf` works as well, but saves the pictures anew. On Ubuntu 22.04 it only says
`attempt to perform an operation not allowed by the security policy`. `img2pdf` works there without any change to the settings.

## Make a large PDF smaller

Mostly it's large because of the pictures in it. Ghostscript (package `ghostscript`) reduces them to 150 dots per inch:

```sh
gs -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -dPDFSETTINGS=/ebook \
  -dPassThroughJPEGImages=false -sOutputFile=smaller.pdf scans.pdf
qpdf --check smaller.pdf
```

Two scanned pages went from 5.8 MB to 243 KB. If the pictures are small already, the file may even get larger. **What is taken out is
gone**, so keep the original, and look at the result before you send it.

Many instructions leave out `-dPassThroughJPEGImages=false`. Then Ghostscript copies small JPEG pictures as they are, and version 10.6, the
one in Ubuntu 26.04, damages some of them: 4 of 60 in our test. `qpdf --check` finds such a file: it says `invalid jpeg data`.

## Remove a password that you know

```sh
qpdf --password=secret --decrypt locked.pdf open.pdf
```

The password is then in the [history of your shell](/commands/history/). With `--password-file=-` instead, it isn't: type the password,
press Enter and then Ctrl+D. The letters are visible while you type. If it's the wrong one, `qpdf` says `invalid password`.

The other way round, this locks a file. The password stands there twice:

```sh
qpdf --encrypt secret secret 256 -- open.pdf locked.pdf
```

## Usual mistakes

- **`invalid range syntax`.** The `--` before the name of the result is missing.
- **`an output file name is required`.** After the `--`, there's no name.
- **`number 9 out of range`.** The file has fewer pages. `z` is always the last one.
- **`page already has text!`** from `ocrmypdf`: this one isn't a scan. For a file with both, use `--skip-text`.
- **`grep Lamp invoice.pdf` finds nothing.** The text inside a PDF is packed. Use `pdfgrep` or `pdftotext`.
- **`can't find PDF header`.** It isn't a PDF, often the error page of a website that was saved under this name. `file invoice.pdf` says
  what it is.
