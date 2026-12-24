---
title: openssl
description: Shows how long a website's certificate is valid, looks into certificate files, makes random passwords and encrypts files.
category: Archives and copies
keywords: [certificate expiry date, check ssl certificate, tls certificate, self-signed certificate, random password, encrypt file, x509, s_client, pem file, crt file]
usage: openssl COMMAND [OPTION]...
options:
  - flags: ["-connect"]
    arg: HOST:PORT
    text: With s_client, connect to this machine and port.
  - flags: ["-servername"]
    arg: NAME
    text: With s_client, ask for the certificate of this name, when -connect has another name or an address.
  - flags: ["-showcerts"]
    text: With s_client, show all certificates that the server sends, not only its own.
  - flags: ["-starttls"]
    arg: PROTOCOL
    text: With s_client, switch to encryption the way this protocol does it, such as smtp or imap.
  - flags: ["-in"]
    arg: FILE
    text: Read this file.
  - flags: ["-out"]
    arg: FILE
    text: Write the result to this file.
  - flags: ["-noout"]
    text: Print only what is asked for, not the certificate or key itself.
  - flags: ["-dates"]
    text: With x509, show from when until when the certificate is valid.
  - flags: ["-enddate"]
    text: With x509, show only when the certificate ends.
  - flags: ["-checkend"]
    arg: SECONDS
    text: With x509, fail if the certificate ends within this many seconds, for scripts.
  - flags: ["-subject"]
    text: With x509, show whom the certificate belongs to.
  - flags: ["-issuer"]
    text: With x509, show who signed the certificate.
  - flags: ["-ext"]
    arg: NAME
    text: With x509, show this part of the certificate, such as subjectAltName for the names of the website.
  - flags: ["-text"]
    text: Show everything that is in the certificate or key in a readable form.
  - flags: ["-base64"]
    text: With rand, print letters, digits, + and / instead of raw bytes; with enc, use base64 text for the encrypted file.
  - flags: ["-hex"]
    text: With rand, print the digits 0 to 9 and the letters a to f instead of raw bytes.
  - flags: ["-aes-256-cbc"]
    text: With enc, use the cipher AES with a key of 256 bits.
  - flags: ["-pbkdf2"]
    text: With enc, make the key from the password in a way that slows down guessing. Always use it.
  - flags: ["-d"]
    text: With enc, decrypt instead of encrypting.
  - flags: ["-pass"]
    arg: SOURCE
    text: With enc, take the password from a place such as file:NAME instead of asking for it.
  - flags: ["-x509"]
    text: With req, make a finished certificate instead of a request for one.
  - flags: ["-newkey"]
    arg: TYPE
    text: With req, also make a new private key, such as rsa:2048.
  - flags: ["-nodes", "-noenc"]
    text: With req, store the private key without a password.
  - flags: ["-days"]
    arg: NUMBER
    text: With req and x509, make the certificate valid for this many days.
  - flags: ["-keyout"]
    arg: FILE
    text: With req, write the private key to this file.
  - flags: ["-subj"]
    arg: NAME
    text: With req, set the owner, such as /CN=localhost, instead of asking for it.
related: [commands/gpg, commands/sha256sum, commands/curl, howto/make-a-password, guides/website-is-down]
exercises: []
---

`openssl` is many tools in one; the first word after it chooses one. It isn't on this practice machine,
so the examples show the output of another.

## How long is a site's certificate valid?

```sh
echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
  openssl x509 -noout -dates
```

```
notBefore=Jan 12 08:14:31 2026 GMT
notAfter=Apr 12 08:14:30 2026 GMT
```

`s_client` connects and receives the certificate, `x509` reads it. After the date in `notAfter`, browsers show
a warning and `curl` refuses. The `echo |` is needed because `s_client` stays connected and waits for you to
type.

For a script, `-checkend` answers with the exit status. This warns two weeks ahead, and also when
no certificate came at all:

```sh
if ! echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
    openssl x509 -noout -checkend $((14 * 24 * 3600)) > /dev/null; then
  echo "shop.example.com: look at the certificate"
fi
```

## For which names, and is it accepted?

```sh
echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
  openssl x509 -noout -subject -issuer -ext subjectAltName
```

```
subject=CN=shop.example.com
issuer=C=US, O=Let's Encrypt, CN=R12
X509v3 Subject Alternative Name:
    DNS:shop.example.com, DNS:www.shop.example.com
```

Browsers compare the address only with the names in the last line; the `CN` in the first one doesn't count any more.
If a name is missing there, visitors who use it get a warning. (Before version 3.2, `openssl` puts spaces around the
`=`, as in `CN = shop.example.com`.)

`openssl s_client` also says whether it trusts the certificate:

```sh
echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
  grep -m 1 'Verify return code'
```

| Answer | Meaning |
|---|---|
| `0 (ok)` | signed by somebody your machine trusts, and still valid |
| `10 (certificate has expired)` | it wasn't renewed, or the web server hasn't loaded the new one |
| `18 (self-signed certificate)` | the server signed it itself, so nobody else vouches for it |
| `20 (unable to get local issuer certificate)` | your machine doesn't know who signed it, for example a company's own authority |
| `21 (unable to verify the first certificate)` | the server sends only its own certificate and not the one in between. Browsers often manage, `curl` doesn't |

It doesn't compare the name. `curl -I https://shop.example.com` does.

## Look into a certificate file

```sh
openssl x509 -in shop.crt -noout -subject -dates
openssl x509 -in shop.crt -noout -text
```

The files are called `.crt`, `.cer` or `.pem` and begin with `-----BEGIN CERTIFICATE-----`. When there are
several in one file, `x509` shows only the first.

Does this private key belong to that certificate? If it does, both lines print the same checksum:

```sh
openssl x509 -in shop.crt -noout -pubkey | sha256sum
openssl pkey -in shop.key -pubout | sha256sum
```

## A random password

```sh
openssl rand -base64 18
openssl rand -hex 20
```

```
eZMOiNf8w9EJ/PS5NcD8MUOa
8f7015e7168af98c3cb3226ee3d90c5c4f435434
```

The number counts bytes, not characters: 18 bytes become 24 characters with `-base64`, 20 become 40 with
`-hex`. Take `-hex` where `/` and `+` would cause trouble, such as in a web address. With more than 48 bytes,
`-base64` prints several lines. Without `openssl`, there are [other ways](/howto/make-a-password/).

## Encrypt a file

```sh
openssl enc -aes-256-cbc -pbkdf2 -in customers.csv -out customers.csv.enc
openssl enc -d -aes-256-cbc -pbkdf2 -in customers.csv.enc -out decrypted.csv
```

The first asks for a password twice, the second (`-d`) decrypts. **Decrypt into a new file**, not over the original:
even with a wrong password, `openssl` writes something into it, and that's rubbish.

Without `-pbkdf2`, passwords can be guessed much faster, and `openssl` prints a warning about "deprecated key
derivation". The file doesn't record which options were used, so whoever opens it has to know them.

If you have the choice, use [`gpg -c`](/commands/gpg/) or `age -p` instead. They remember the options
themselves, and they notice when somebody has changed the encrypted file. `enc` doesn't.

## A certificate for testing

```sh
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout test.key -out test.crt \
  -subj '/CN=localhost' -addext 'subjectAltName=DNS:localhost'
```

This makes a key and a certificate that is signed with the same key (*self-signed*). It's good enough for a web server
on your own machine: `curl --cacert test.crt https://localhost` accepts it, browsers warn. For a real website,
Let's Encrypt gives you a certificate that everybody accepts, free of charge.

## Usual mistakes

- **The command doesn't end.** `echo |` is missing in front of `s_client`. Press Ctrl+C.
- **`Could not find certificate from <stdin>`**, in older versions `Could not read certificate` or `unable to load
  certificate`: there was no connection, so `x509` got nothing. Leave out `2> /dev/null` to see why.
- **`-connect https://shop.example.com/`**: it wants a name and a port, `shop.example.com:443`.
- **"bad decrypt"**: the password is wrong, or the options aren't the ones used for encrypting. **"bad magic
  number"**: this file wasn't encrypted with `openssl enc`.
- **A mail server on port 25 or 587** begins without encryption. Add `-starttls smtp`.
- **On a Mac**, `openssl` is a different program with the same name, LibreSSL, and some options are missing.
  `openssl version` tells you which one you have.
