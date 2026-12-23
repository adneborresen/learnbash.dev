---
title: tcpdump
description: "Shows the network packets that arrive and leave, to find out whether a request reaches the server at all."
category: Network
keywords: [packet capture, sniff network traffic, wireshark, is anything arriving, capture packets, network debugging, pcap file, firewall blocks connection, network traffic of a port]
usage: tcpdump [OPTION]... [FILTER]
options:
  - flags: ["-i", "--interface"]
    arg: NAME
    text: "Listen on this network interface, such as eth0; any means all of them."
  - flags: ["-n"]
    text: Show addresses and ports as numbers instead of looking up their names.
  - flags: ["-c"]
    arg: NUMBER
    text: Stop after this many packets.
  - flags: ["-w"]
    arg: FILE
    text: Save the packets in a file, for example for Wireshark, instead of showing them.
  - flags: ["-r"]
    arg: FILE
    text: Read packets from a file that was saved with -w.
  - flags: ["-s", "--snapshot-length"]
    arg: BYTES
    text: Keep only this many bytes of each packet, so that less of the contents is recorded.
  - flags: ["-A"]
    text: Also show the contents of the packets as text.
  - flags: ["-X"]
    text: Also show the contents of the packets, as hexadecimal numbers and as text next to each other.
  - flags: ["-l"]
    text: Pass on each line at once, so that a grep behind the pipe doesn't have to wait.
  - flags: ["-tttt"]
    text: Show the date in front of the time.
  - flags: ["-q"]
    text: Show less about each packet, so that the lines are shorter.
  - flags: ["-v"]
    text: Show more about each packet; -vv and -vvv show even more.
  - flags: ["-e"]
    text: Also show the hardware addresses (MAC) of the network cards.
  - flags: ["-D", "--list-interfaces"]
    text: List the network interfaces that you can listen on.
related: [commands/ss, commands/nc, commands/ufw, errors/connection-timed-out, guides/networking-basics]
exercises: []
---

`tcpdump` isn't on this practice machine. The output here comes from an Ubuntu that sent requests to itself. If it's
missing on your server, install the package `tcpdump`.

## Capture as little as possible

You see what goes through the network, and that can be other people's data: whom they talk to and, without
encryption, what they say, including passwords. So capture only on machines that you're responsible for, only
the port and the address that you need, and only for as long as necessary. Delete the files afterwards.

That's also why it needs `sudo`.

## Does the request arrive?

Somebody can't reach your website. Is the problem in the network, or on the server? Listen on the port, and let
them try again:

```sh
sudo tcpdump -n -i any port 80 and host 203.0.113.25
```

`-n` shows numbers instead of names, `-i any` listens on all network interfaces. After `port` and `host` come
the port and the address of the person who tries it. Press Ctrl+C to stop.

```
10:39:20.541717 lo    In  IP 203.0.113.25.56856 > 192.168.1.20.80: Flags [S], seq 788924837, …
10:39:20.541725 lo    In  IP 192.168.1.20.80 > 203.0.113.25.56856: Flags [S.], seq 526215370, …
10:39:20.541730 lo    In  IP 203.0.113.25.56856 > 192.168.1.20.80: Flags [.], ack 1, …
10:39:20.541774 lo    In  IP 203.0.113.25.56856 > 192.168.1.20.80: Flags [P.], …: HTTP: GET / HTTP/1.1
```

Each line is a packet: the time, the interface, the direction, then who sent it to whom. The number after the
last dot of an address is the port. (Both addresses belong to the test machine, so it says `lo`. On a server,
you'd see the name of its network card, such as `eth0`.)

The letters in brackets tell the story:

| Flags | Meaning |
|---|---|
| `[S]` | "I'd like to connect" |
| `[S.]` | "yes, go on" |
| `[.]` | "received" |
| `[P.]` | here is data |
| `[F.]` | "I'm done" |
| `[R]`, `[R.]` | "no", or the connection was broken off |

## What does it mean?

| You see | The problem |
|---|---|
| nothing | the request doesn't get here: wrong address, DNS, or a firewall before the server |
| `[S]` again and again, and no answer | it arrives, but this server drops it: its own firewall, or the way back is missing |
| `[S]`, then `[R.]` | no program listens on this port |
| `[S]`, `[S.]`, `[.]` and then data | the network is fine. Look at the program and its log |

This is the second case. The same request comes again and again, because nobody answers:

```
10:39:30.625184 lo    In  IP 203.0.113.25.35036 > 192.168.1.20.3306: Flags [S], seq 3822524998, …
10:39:31.651006 lo    In  IP 203.0.113.25.35036 > 192.168.1.20.3306: Flags [S], seq 3822524998, …
10:39:32.674993 lo    In  IP 203.0.113.25.35036 > 192.168.1.20.3306: Flags [S], seq 3822524998, …
```

`tcpdump` sees what arrives *before* the server's own firewall. That's what makes it useful here.

## Choose what you see

The filter comes last. Without one, you see everything, including your own SSH connection, where every line of
output causes new packets.

```sh
sudo tcpdump -n -i any port 443
sudo tcpdump -n -i any host 203.0.113.25 and not port 22
sudo tcpdump -n -i any 'port 80 or port 443'
sudo tcpdump -n -i any 'tcp port 80 and src host 203.0.113.25'
sudo tcpdump -n -i any port 53            # questions to DNS and the answers
sudo tcpdump -n -i any icmp               # ping
```

Quote a filter with brackets or other characters that mean something to the shell. `-c 20` stops after 20
packets. `-q` makes the lines shorter, and `-A` also shows the contents.

## Save it for Wireshark

Wireshark shows the same packets in a window, and explains them. Record on the server, and look at the file on
your own machine:

```sh
sudo tcpdump -n -i any -c 1000 -w shop.pcap port 80
```

With `-w`, the packets don't appear on the screen, only how many there were at the end. Then, on your machine:

```sh
scp web01:shop.pcap .
wireshark shop.pcap
```

`tcpdump -n -r shop.pcap` shows the file in the terminal, and takes a filter as well. Files that you record
contain everything that was sent. With `-s 96`, only the beginning of each packet is kept, which is enough to
see who talks to whom.

## Usual mistakes

- **`You don't have permission to perform this capture on that device`**: `sudo` is missing.
- **Nothing appears.** Without `-i any`, `tcpdump` listens on only one interface, and that may be the wrong one.
  Requests from the machine to itself go through `lo`.
- **`can't parse filter expression: syntax error`**: a word is missing. An address needs `host` in front of it,
  and between two conditions there's `and`.
- **The contents can't be read.** With HTTPS, that's how it should be. Look at the log of the server instead.
- **`tcpdump … | grep` shows nothing for a long time.** `tcpdump` collects many lines before it passes them on. Add
  `-l`.
- **`Permission denied` for the file after `-w`, although you used `sudo`.** On Ubuntu, a security rule allows
  `tcpdump` only file names that end in `.pcap`, `.pcapng` or `.cap`, except in your home folder and in `/tmp`.
- **It's slow and shows itself.** Without `-n`, it asks DNS for the name of each address, and you see these
  questions as well.
- **Left running with `-w`.** The file fills the disk. Always use `-c`, or `timeout 60` in front of it.
