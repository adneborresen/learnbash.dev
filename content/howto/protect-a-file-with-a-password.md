---
title: How do I protect a file with a password?
description: Encrypt a file or folder with gpg -c or openssl, why zip -e isn't enough, and what still lies around unprotected afterwards.
category: Files and folders
keywords: [encrypt file with password, password protect folder, gpg symmetric, decrypt file, password protected zip, 7z password, openssl enc, lock a file, encrypt before sending]
related: [commands/gpg, commands/openssl, commands/chmod, commands/shred, howto/make-a-password, howto/work-with-pdfs, guides/encrypt-a-disk]
exercises: [permissions-in-numbers]
setup: |
  printf 'name;phone\nAda Holm;555-0101\n' > customers.csv
---

```sh
gpg -c customers.csv                         # asks for a password twice
gpg -o customers.csv -d customers.csv.gpg    # decrypts it again
```

The first line writes the encrypted file `customers.csv.gpg`. The original stays where it is, readable as before. Check
that you can decrypt the new file, and only then delete the original:

```sh
gpg -d customers.csv.gpg | cmp - customers.csv && rm customers.csv
```

`gpg` isn't on this practice machine. It's part of most Linux systems; the package is called `gnupg`. If you
forget the password, nobody can open the file any more. Choose a [long one](/howto/make-a-password/) and keep it in a
password manager.

## A folder

Pack it into one file first. Here the archive goes directly to `gpg`:

```sh
GPG_TTY=$(tty); export GPG_TTY
tar -cz customers | gpg -c -o customers.tar.gz.gpg
gpg -d customers.tar.gz.gpg | tar -xz
```

The first line tells `gpg` on which terminal to ask for the password. Without it, the second one fails on a server with
`Inappropriate ioctl for device`, because the input comes from `tar`. The last line unpacks the folder again.

## Without `gpg`

`openssl` is on nearly every server. The options have to be the same both times, so write them down:

```sh
openssl enc -aes-256-cbc -pbkdf2 -in customers.csv -out customers.csv.enc
openssl enc -d -aes-256-cbc -pbkdf2 -in customers.csv.enc -out decrypted.csv
```

`-pbkdf2` slows down somebody who tries out many passwords. When you decrypt, give `-out` a new name: with a wrong
password, `openssl` says `bad decrypt`, but has written rubbish into that file by then.

## For somebody who uses Windows

Not `zip -e`. Its encryption is from the 1990s. Somebody who knows a small part of one of the files can open the archive
without the password, however long that is, and everybody can read the names of the files. Use 7-Zip, which exists for
both systems. On Linux, the package is `7zip`, on older versions `p7zip-full`:

```sh
7z a -p -mhe=on customers.7z customers.csv
```

`-p` asks for the password, `-mhe=on` hides the names too. Send the password another way than the file, for example by
phone.

## Only against others on the same machine

Then you need no password. Take away the read permission from everybody else:

```run
chmod 600 customers.csv
ls -l customers.csv | cut -c 1-10
```

```output
-rw-------
```

An administrator can still read it, and so can somebody who takes the disk out.

## What's still unprotected

- **The original**, and its copies: in the backup, the trash, an e-mail, in Git, or as `customers.csv~` from an editor.
- **The deleted original.** Until the disk writes something else there, its contents can be brought back. `shred -u`
  overwrites them first, but not reliably on an SSD. If a laptop may get lost, encrypt the whole disk.
- **The history.** A password in a command, as in `7z -pSECRET` or `openssl … -pass pass:SECRET`, is stored in
  `~/.bash_history`. While the command runs, others can see it with `ps`. Let the program ask.

## Usual mistakes

- **`gpg -d` doesn't ask for the password.** It remembers it for some minutes. `gpgconf --kill gpg-agent` ends that.
- **`gpg: decryption failed: Bad session key`** means that the password was wrong.
