---
title: gpg
description: Encrypts files with a password or for another person, and checks whether a download really comes from its makers.
category: Archives and copies
keywords: [encrypt file, decrypt file, password protect file, verify signature, pgp, asc file, sig file, gnupg, public key, good signature]
usage: gpg [OPTION]... [FILE]...
options:
  - flags: ["-c", "--symmetric"]
    text: Encrypt the file with a password.
  - flags: ["-d", "--decrypt"]
    text: Decrypt the file and print what was in it.
  - flags: ["-o", "--output"]
    arg: FILE
    text: Write the result to this file.
  - flags: ["--verify"]
    text: Check a signature. Give the signature first, then the file it belongs to.
  - flags: ["--import"]
    text: Add the keys in a file to your collection.
  - flags: ["--show-keys"]
    text: Show the keys in a file without adding them to your collection.
  - flags: ["-k", "--list-keys"]
    text: List the public keys in your collection.
  - flags: ["--fingerprint"]
    text: List keys with their fingerprints in groups of four, to compare them.
  - flags: ["-e", "--encrypt"]
    text: Encrypt for the people named with -r, so that only their private keys can open it.
  - flags: ["-r", "--recipient"]
    arg: NAME
    text: Encrypt for this person, given by e-mail address or key.
  - flags: ["-b", "--detach-sign"]
    text: Sign a file, and put the signature in a file of its own.
  - flags: ["-a", "--armor"]
    text: Write the result as text instead of binary data.
  - flags: ["--dearmor"]
    text: Turn a key in text form into the binary form.
  - flags: ["--export"]
    text: Print a public key from your collection, to give it to others.
  - flags: ["--full-generate-key"]
    text: Create a key pair of your own, and ask for the details.
  - flags: ["-K", "--list-secret-keys"]
    text: List your own key pairs, the ones whose private half you have.
  - flags: ["--recv-keys"]
    arg: KEY
    text: Fetch this key from a key server and add it to your collection.
  - flags: ["--keyserver"]
    arg: ADDRESS
    text: Use this key server, together with --recv-keys.
  - flags: ["--batch"]
    text: Never ask anything, for scripts.
  - flags: ["--yes"]
    text: Answer questions with yes, for example whether to overwrite a file.
  - flags: ["--pinentry-mode"]
    arg: MODE
    text: Choose how the password is asked for; loopback takes it from the command itself, for scripts.
  - flags: ["--trust-model"]
    arg: MODEL
    text: Choose how gpg decides which keys to trust; always uses any key without asking, for scripts.
  - flags: ["--passphrase-file"]
    arg: FILE
    text: Read the password from the first line of this file.
related: [commands/openssl, commands/sha256sum, commands/tar, howto/keep-passwords-out-of-scripts, guides/backups]
exercises: []
---

`gpg` isn't on this practice machine, so the output here comes from another one, with version 2.4.

## Encrypt a file with a password

```sh
gpg -c customers.csv
```

It asks for a password twice and creates `customers.csv.gpg`. The original stays where it is. Before you
delete it, check that you can get it back:

```sh
gpg -d customers.csv.gpg | cmp - customers.csv && echo "same contents"
```

It may not ask for the password now, because `gpg` remembers it for a few minutes.

To decrypt into a file, say which with `-o`. If it exists already, `gpg` asks before it overwrites it. Without `-o`,
the contents appear on the screen:

```sh
gpg -o customers.csv -d customers.csv.gpg
```

```
gpg: AES256.CFB encrypted data
gpg: encrypted with 1 passphrase
```

If you forget the password, nobody can open the file any more. If the file is for somebody else, send the password
another way, for example by phone.

For a folder, make an archive first. This needs no unencrypted file in between:

```sh
GPG_TTY=$(tty); export GPG_TTY
tar -cz customers | gpg -c -o customers.tar.gz.gpg
gpg -d customers.tar.gz.gpg | tar -xz
```

The first line tells `gpg` on which terminal to ask for the password. The input comes from `tar` here, so on a
server it can't find out by itself, and stops with "Inappropriate ioctl for device". On a desktop, a window asks.

## Check the signature of a download

Many projects offer a small file next to the download, with the same name and `.asc` or `.sig` at the end.
It's a signature, made with the project's private key. To check it, you need three things: the download, the
signature, and the project's public key from its website.

```sh
gpg --show-keys release-key.asc
gpg --import release-key.asc
gpg --verify tool-2.4.tar.gz.asc tool-2.4.tar.gz
```

The last one prints:

```
gpg: Signature made Mon Mar  2 09:12:08 2026 UTC
gpg:                using EDDSA key D21EDE933D1EBCA21E8CA148546F2EADEA69307D
gpg: Good signature from "Tool Release Signing Key <release@example.org>" [unknown]
gpg: WARNING: This key is not certified with a trusted signature!
gpg:          There is no indication that the signature belongs to the owner.
Primary key fingerprint: D21E DE93 3D1E BCA2 1E8C  A148 546F 2EAD EA69 307D
```

| Message | Meaning |
|---|---|
| `Good signature` | the file is exactly what the owner of this key signed |
| `BAD signature` | the file or the signature was changed or is damaged. Don't use the file |
| `Can't check signature: No public key` | you haven't imported the key yet |

The warning is normal. It says that `gpg` can't know whose key this is: anyone can create one with any name.
**You** find out by comparing the fingerprint in the last line with the one the project publishes, best in
a second place such as its documentation or the package of your system.

Sometimes only the list of checksums is signed. Then check the list first, and the file with the list:

```sh
gpg --verify SHA256SUMS.asc SHA256SUMS && sha256sum -c --ignore-missing SHA256SUMS
```

## Encrypt for another person

No password has to be shared. You use the other person's public key, and only their private key opens the file:

```sh
gpg --import ada.asc
gpg -e -r ada@example.com customers.csv
```

`gpg` asks whether you're sure that the key belongs to this person. Compare the fingerprint with them, for example on
the phone, before you answer `y`. Afterwards you can't open `customers.csv.gpg` yourself, unless you name your own
key too, with a second `-r`.

To receive such files, create a key pair once, and give away the public half:

```sh
gpg --full-generate-key
gpg --armor --export you@example.com > my-public-key.asc
```

## A key for apt

Instructions for installing programs on Ubuntu often contain a line like this:

```sh
curl -fsSL https://packages.example.com/key.asc |
  sudo gpg --dearmor -o /etc/apt/keyrings/example.gpg
```

It encrypts nothing. `--dearmor` turns the public key from text into binary form, and `apt` later uses it to
check the packages from that address.

## In scripts

Nobody is there to type, so the password comes from a file that only you can read:

```sh
gpg --batch --pinentry-mode loopback --passphrase-file ~/.backup-password \
  -o shop.tar.gz.gpg -c shop.tar.gz
```

For backups, encrypting with a public key is better still: the server then has nothing that could open them. Keep the
private key somewhere else, and try to restore one. `--trust-model always` leaves out the question about the key:

```sh
gpg --batch --trust-model always -r backup@example.com -o shop.tar.gz.gpg -e shop.tar.gz
```

`gpg --verify` fails when the signature is bad or the key is missing, so `gpg --verify … || exit 1` stops a
script. It's satisfied with *any* key in your collection, so import only keys that you have checked.

## Usual mistakes

- **"Inappropriate ioctl for device"**: `gpg` doesn't know on which terminal to ask. Put the line
  `GPG_TTY=$(tty); export GPG_TTY` into `~/.bashrc` and open a new terminal.
- **It decrypts without asking for the password.** You typed it a few minutes ago, and a helper program,
  `gpg-agent`, remembers it for a while. `gpgconf --kill gpg-agent` makes it forget.
- **"decryption failed: Bad session key"**: with a password, this means that it was the wrong one.
- **Trusting "Good signature" alone.** If the key came from the same place as a manipulated file, it fits
  that file. The fingerprint is what counts.
- **"command not found"**: the package is called `gnupg` on Debian and Ubuntu, and on a Mac with Homebrew.
