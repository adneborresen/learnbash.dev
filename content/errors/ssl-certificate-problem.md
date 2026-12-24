---
title: "SSL certificate problem"
description: "curl or Git can't verify the server's certificate: it has expired, is incomplete, or comes from an authority your computer doesn't know."
category: Running commands
keywords: ["curl: (60) SSL certificate problem", "unable to get local issuer certificate", "certificate has expired", "self-signed certificate in certificate chain", "certificate is not yet valid", "certificate verify failed", "cannot verify certificate, issued by", "no alternative certificate subject name matches target host name", "server certificate verification failed", "curl ignore ssl", "git ssl error", "curl: (35) wrong version number"]
related: [commands/curl, commands/openssl, commands/wget, guides/website-is-down, errors/connection-refused, howto/use-a-proxy, howto/is-the-clock-right]
exercises: []
---

## What it means

A web address with `https` promises two things: nobody can read along, and you're talking to the right server. For the
second, the server shows a certificate, signed by an authority that your computer trusts. Here this check failed, so the
program stopped before it sent your request.

```
curl: (60) SSL certificate problem: certificate has expired
More details here: https://curl.se/docs/sslcerts.html
```

`git` puts it like this:

```
fatal: unable to access 'https://git.shop.example/site.git/': SSL certificate problem:
unable to get local issuer certificate
```

The `git` of Debian and Ubuntu says `server certificate verification failed` instead, without a reason, and `wget`
says `cannot verify shop.example's certificate`, with the reason in the next line. This practice machine has neither
internet nor `openssl`, so the examples on this page can't be run here.

The words after the colon say what's wrong:

| Reason | Usual cause |
|---|---|
| `certificate has expired` | It wasn't renewed, or the server still uses the old one. Or your clock is wrong |
| `certificate is not yet valid` | Your clock is wrong |
| `unable to get local issuer certificate` | The server leaves out part of the chain, or the authority is unknown to your computer |
| `self-signed certificate` | A test server that signed its own certificate |
| `self-signed certificate in certificate chain` | An authority of your company, often [a proxy](/howto/use-a-proxy/) that reads the traffic |
| `no alternative certificate subject name matches target host name` | The certificate is for another name |

Older versions write `self signed` without the hyphen.

## Look at the clock

A certificate is valid from one date to another. On a computer whose clock is wrong, many or all web addresses fail:

```sh
date
timedatectl
```

If the date is wrong, `sudo timedatectl set-ntp true` sets it from the internet, now and in future.
If that changes nothing, see [how to check the clock](/howto/is-the-clock-right/).

## Look at the certificate

```sh
openssl s_client -connect shop.example:443 -servername shop.example \
  < /dev/null 2> /dev/null | openssl x509 -noout -subject -issuer -dates
```

```
subject=CN = shop.example
issuer=C = US, O = Let's Encrypt, CN = R11
notBefore=Sep 14 06:12:40 2026 GMT
notAfter=Dec 13 06:12:39 2026 GMT
```

The first command connects and fetches the certificate, the second prints who it's for, who signed it, and until when
it's valid.

## It has expired

If it's not your server, only its owner can renew the certificate. Tell them.

On your own server, renew it, then let the web server load the new file. The second step is often what's missing: the file
on the disk is new, but nginx still uses the one it read months ago.

```sh
sudo certbot renew
sudo systemctl reload nginx
```

A renewal that somebody has to remember will be forgotten. `systemctl list-timers` shows whether the one of `certbot` is
there.

If the certificate is valid and an **old computer** says that it has expired, its list of authorities is out of date. Update
the package `ca-certificates`.

## It works in the browser, but not in curl

Then the server probably doesn't send the whole chain. Between its certificate and the authority that your computer knows
there is usually another one, the intermediate certificate. Browsers mostly find it by themselves, `curl` on Linux
doesn't. See what the server sends:

```sh
openssl s_client -connect shop.example:443 -servername shop.example \
  < /dev/null 2> /dev/null | grep -A 1 '^ [0-9] s:'
```

```
 0 s:CN = shop.example
   i:C = US, O = Let's Encrypt, CN = R11
```

`s` is who the certificate is for, `i` is who signed it. This list ends with number 0, so the one of `R11` is missing. The
web server needs the file with all of them. From Let's Encrypt, that's `fullchain.pem` and not `cert.pem`:

```
ssl_certificate     /etc/letsencrypt/live/shop.example/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/shop.example/privkey.pem;
```

## The authority is your own

Companies often sign the certificates of internal servers themselves. Get the certificate of that authority from the
people who run it, not from the server that you want to check. For a single command:

```sh
curl --cacert shop-ca.pem https://intranet.shop.example/
```

For all programs, add it to the list of the system. On Debian and Ubuntu, the name must end in `.crt`:

```sh
sudo cp shop-ca.pem /usr/local/share/ca-certificates/shop-ca.crt
sudo update-ca-certificates
```

On Fedora, copy it to `/etc/pki/ca-trust/source/anchors/` and run `sudo update-ca-trust`.

Some programs bring their own list. Node reads `NODE_EXTRA_CA_CERTS`, Python's requests `REQUESTS_CA_BUNDLE`: set the
variable to the path of the file. For Git and one server only:

```sh
git config --global http.https://git.shop.example/.sslCAInfo ~/shop-ca.pem
```

## In a container

Small images often come without any list of authorities, and then every address fails. Install it in the image:

```sh
apt-get update && apt-get install -y ca-certificates
```

On Alpine, it's `apk add ca-certificates`.

## Usual mistakes

- **`curl -k`, `wget --no-check-certificate`, `git config http.sslVerify false`.** They don't repair anything. They switch
  the check off, and from then on anybody on the way can read and change what is sent, including your password. In a
  script, nobody notices when that happens.
- **Another name than in the certificate.** `https://192.0.2.10/` or `https://web01/` fails when the certificate is for
  `shop.example`. To test one certain server under the right name:
  `curl --resolve shop.example:443:192.0.2.10 https://shop.example/`.
- **`https://` for a port where the server speaks only `http`.** That gives another message: `wrong version number`.
