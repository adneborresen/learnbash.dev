---
title: How do I see what hardware a machine has?
description: "Show the processor, memory, disks, cards and model of a Linux machine in the terminal, and find out whether it's a virtual one."
category: Programs and the machine
keywords: [hardware info linux, cpu model, how much ram, graphics card linux, lscpu, lspci, dmidecode, is this a virtual machine, serial number, motherboard, cpu temperature, lm-sensors, gpu, usb devices, lsusb, battery, laptop battery]
related: [commands/nproc, commands/free, commands/lsblk, howto/which-linux-is-this, commands/dmesg, commands/modprobe]
exercises: []
---

```sh
lscpu                             # the processor
free -h                           # the memory
lsblk -d -o NAME,SIZE,MODEL       # the disks
lspci                             # graphics, network and other cards
cat /sys/class/dmi/id/product_name    # the model of the computer
```

None of them changes anything or needs `sudo`. Only `free` works on this practice machine: it's a computer that your browser
imitates, without disks or cards.

## Processor and memory, on any Linux

If a command is missing, ask the kernel. The files in `/proc` are always there:

```run
grep -m 1 'model name' /proc/cpuinfo
nproc
grep MemTotal /proc/meminfo
```

```output
model name	: Pentium III (Katmai)
1
MemTotal: … kB
```

`nproc` counts what can run at the same time. That's often twice the number of cores: see
[which processor it is](/commands/nproc/#which-processor-is-it). On ARM machines, such as a Raspberry Pi, the line
`model name` is often missing.

## Which graphics card, which network card?

```sh
lspci -k | grep -A 3 -E 'VGA|3D|Ethernet|Network'
```

```
00:02.0 VGA compatible controller: Intel Corporation WhiskeyLake-U GT2 [UHD Graphics 620] (rev 02)
        Subsystem: Lenovo …
        Kernel driver in use: i915
        Kernel modules: i915
```

`-k` adds the driver. If the line `Kernel driver in use` is missing, Linux has no driver for this card, which is the usual
reason why it doesn't work. `lsusb` lists what's connected by USB.

## Is it a virtual machine?

```sh
systemd-detect-virt
```

It prints `kvm`, `vmware`, `oracle` for VirtualBox, `microsoft` for Hyper-V, `docker` in a container, and `none` on real
hardware. Without systemd, look at what the processor reports. In a virtual machine it has the mark `hypervisor`:

```run
grep -m 1 -o hypervisor /proc/cpuinfo
```

```output
hypervisor
```

If this prints nothing, it's most likely a real computer. That works with Intel and AMD, not with ARM.

## Memory modules, motherboard, serial number

`dmidecode` reads what the manufacturer wrote into the machine:

```sh
sudo dmidecode -t memory | grep -E '^\s(Size|Type|Speed|Locator):'
sudo dmidecode -t baseboard
sudo dmidecode -s system-serial-number
```

The first command shows every memory slot, also the empty ones: `Size: No Module Installed`. So you know what fits before
you open the case. `baseboard` is the motherboard. In a virtual machine, most of this is invented or missing.

## How hot is it?

```sh
sudo apt install lm-sensors
sensors
```

It prints a line for each sensor, for example `Core 0: +45.0°C (high = +80.0°C, crit = +100.0°C)`. From `high` on, all fans should be running. Near `crit`, the processor slows itself
down to protect itself; look at fans and dust. If there's nothing, `sudo sensors-detect` looks for more sensors. Press Enter at each question, but answer `yes` to the last
one, whether it should add the lines to `/etc/modules`. Then restart. On a Raspberry Pi, it's `vcgencmd measure_temp`.

In a virtual machine you get `No sensors found!`. The provider looks after the temperature there. (Ours is one too, so the example line isn't from us.)

## The battery of a laptop

```sh
cat /sys/class/power_supply/BAT*/capacity    # percent
cat /sys/class/power_supply/BAT*/status      # Charging, Discharging, Full …
```

`upower -d` shows more, for example under `capacity` how much of its first strength the battery still has.

## Everything in one file

For a support request or your notes, `sudo lshw -short` prints one line per part. You may have to install `lshw` first.

## Usual mistakes

- **Less than you paid for.** `free` leaves out what's reserved for the kernel and the graphics, so 16 GB of memory show as
  about 15. `lsblk` counts in units of 1024 and the makers of disks in units of 1000: 250 GB show as 232.9.
- **`command not found`**: `lspci` is in the package `pciutils`, `lsusb` in `usbutils`.
- **In a container** you see the hardware of the machine around it, not the part you may use.
- **On a Mac**, it's `system_profiler SPHardwareDataType`. On a Raspberry Pi, `cat /proc/device-tree/model` prints the
  model.
