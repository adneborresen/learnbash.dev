---
title: How fast is my network?
description: "Measure a Linux machine's download speed with curl, and the speed between two machines with iperf3. Bits and bytes, lost packets, and why it's slower than promised."
category: Network
keywords: [speed test linux terminal, internet speed command line, iperf3, bandwidth test, measure download speed, network throughput, mbit to mb, slow network, slow wifi, ethtool speed, speedtest-cli, packet loss test]
related: [commands/ping, commands/traceroute, commands/curl, commands/nc, guides/networking-basics, commands/ufw]
exercises: []
---

This shows how fast a machine downloads from the internet, in megabits per second. Each run uses 40 MB of your data:

```sh
curl -fsS -o /dev/null -w '%{speed_download}\n' http://archive.ubuntu.com/ubuntu/ls-lR.gz |
  awk '{ printf "%.0f Mbit/s\n", $1 * 8 / 1000000 }'
```

```
121 Mbit/s
```

It downloads a long list from Ubuntu's server and throws it away. `-w` prints the average speed at the end.

For the speed between two machines of your own, use [`iperf3`](#between-two-machines). This practice machine has no network. We ran the
examples in Ubuntu containers, and limited the line between two of them to 1 Gbit/s, like an ordinary network cable.

## Bits and bytes

Providers and network cards count **bits**: 100 Mbit/s. Programs that copy files count **bytes**: 12.5 MB/s. That's the same speed,
because a byte has 8 bits. Divide the provider's number by 8 before you compare. With 1 Gbit/s, a copy reaches about 115 MB/s at best.

`curl`, `scp` and `rsync` show bytes. That's why the command above multiplies by 8.

## Measure more than once

```
$ url=http://archive.ubuntu.com/ubuntu/ls-lR.gz
$ for i in 1 2 3; do
>   curl -fsS -o /dev/null -w '%{size_download} bytes in %{time_total} s: %{speed_download} bytes/s\n' "$url"
> done
41131907 bytes in 0.771158 s: 53337846 bytes/s
41131907 bytes in 3.007366 s: 13677053 bytes/s
41131907 bytes in 2.562719 s: 16050104 bytes/s
```

These are 427, 109 and 128 Mbit/s, within ten seconds. The other server and the way to it are part of the result. So repeat it, also at
another time of day and with another server. If it's over in a second or two, take a larger file, for example the image of a Linux
distribution: a connection needs a moment to reach its full speed.

## Between two machines

Install `iperf3` on both: `sudo apt install iperf3`, or `sudo dnf install iperf3`. Debian and Ubuntu may ask whether it should start by
itself as a daemon, a program in the background. Answer no. On the first machine, start the side that waits:

```sh
iperf3 -s
```

On the second, give the name of the first, or its address (`hostname -I` shows it there):

```
$ iperf3 -c web01 -t 5
…
[ ID] Interval           Transfer     Bitrate         Retr
[  5]   0.00-5.00   sec   572 MBytes   960 Mbits/sec    0             sender
[  5]   0.00-5.00   sec   570 MBytes   957 Mbits/sec                  receiver
```

The last line counts: 957 Mbit/s arrived. A few per cent are always missing, because each packet carries addresses too. `Retr` is the
number of packets that had to be sent again, because they were lost on the way.

This was the way from the second machine to the first. `-R` measures the other direction:

| Option | What it does |
|---|---|
| `-R` | The other machine sends |
| `-t 30` | Measures for 30 seconds instead of 10 |
| `-P 4` | Four connections at once; look at the lines with `[SUM]`. Much faster? Then one connection alone can't fill this line |

If there's a firewall on the first machine, open the port for your own network only:

```sh
sudo ufw allow from 192.168.1.0/24 to any port 5201 proto tcp
sudo ufw delete allow from 192.168.1.0/24 to any port 5201 proto tcp    # when you're done
```

Then stop `iperf3 -s` with Ctrl+C as well. Whoever reaches it can fill your line.

Without `iperf3`, send zeros through SSH, and throw them away on the other side:

```
$ dd if=/dev/zero bs=1M count=500 | ssh web01 'cat > /dev/null'
…
524288000 bytes (524 MB, 500 MiB) copied, 4.56896 s, 115 MB/s
```

SSH encrypts everything, so on a very fast network or a small computer, you measure the processor instead.

## Slow in spite of a fast line: delay and lost packets

A website consists of many small files. For those, the time to the server and back counts more than the Mbit/s. A line that loses packets
is slow with everything. Test the way to your router first. (`ip route | grep default` shows its address, behind the word `via`.)

```
$ ping -c 100 -i 0.2 -q 192.168.1.1
…
100 packets transmitted, 89 received, 11% packet loss, time 19995ms
rtt min/avg/max/mdev = 15.595/31.559/49.186/7.097 ms
```

This line is bad, because we made it so for the example. With a cable, the loss should be 0%, and `avg` 1 ms or less. If the router is fine,
`mtr` shows [at which station packets get lost](/commands/traceroute/#watch-it-for-a-while).

## The network card and the Wi-Fi

```sh
ip -br link                         # the names of the cards
sudo ethtool enp0s5 | grep Speed    # with a cable
sudo iw dev wlp3s0 link             # with Wi-Fi
```

With a cable, `Speed: 1000Mb/s` is usual. If it says `100Mb/s` although both sides can do more, try another cable first. In a virtual
machine, the answer is `Unknown!` or a number that means nothing. If a program is missing, its package is called `ethtool` or `iw`.

With Wi-Fi, look at `signal`: -50 dBm is strong, -80 dBm is weak. `tx bitrate` is the speed that both sides agreed on. You never get all
of it, because the devices take turns, and each packet has to be confirmed. (We had no Wi-Fi to try this on.)

## Which part is the slow one?

Measure one piece after the other, from near to far:

1. This machine to another one at home, both with a cable: `iperf3`. If this is slow, it's a cable, a card or the router.
2. The same over Wi-Fi. If only this is slow, move closer to the router, or use the 5 GHz network.
3. The internet, with a cable: `curl`. If only this is slow, compare with your contract, and ask the provider.

If all three are fast, it isn't the network. A copy also waits for the disk, see [`iostat`](/commands/iostat/), and thousands of small files
take longer than a large one.

## Usual mistakes

- **`unable to connect to server - server may have stopped running or use a different port, firewall issue, etc.: Connection refused`**:
  `iperf3 -s` isn't running on the other machine. If you wait for two minutes, and the end is `Connection timed out`, a firewall is in the
  way.
- **`the server is busy running a test. try again later`**: it serves one at a time.
- **`0 Mbit/s`** from `curl`: the address is wrong. The line above it says `The requested URL returned error: 404`.
- **`iperf3 -u` shows 1.05 Mbits/sec.** With UDP, it sends only 1 Mbit/s unless you name a speed, such as `-b 100M`. For the speed of a
  line, leave out `-u`.
- **Measuring over a VPN, or while a backup runs.** You get what's left over.
