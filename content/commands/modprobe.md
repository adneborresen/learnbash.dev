---
title: modprobe
description: Loads and removes kernel modules, which are the drivers and additional parts of the Linux kernel. Also covers lsmod, modinfo and depmod.
category: Disk and system
keywords: [lsmod, modinfo, depmod, kernel module, driver, load driver, blacklist module, rmmod, insmod, "Module not found in directory", "Module is in use", "/etc/modprobe.d"]
usage: modprobe [OPTION]... MODULE [NAME=VALUE]...
options:
  - flags: ["-r", "--remove"]
    text: Remove the module from the running kernel, and also the modules that only it needed.
  - flags: ["-v", "--verbose"]
    text: Print what is done, with the files of the modules and their options.
  - flags: ["-n", "--dry-run"]
    text: Do everything except loading or removing. Useful together with -v.
  - flags: ["--show-depends"]
    text: Only list the files that would be loaded, in the right order.
  - flags: ["-c", "--showconfig"]
    text: Print all settings from /etc/modprobe.d and the other folders.
related: [howto/what-hardware-is-this, commands/dmesg, commands/uname, commands/sysctl, guides/how-linux-starts, guides/wireguard]
exercises: []
---

The kernel is the core of Linux. Parts that not every machine needs, such as drivers, file systems and VPNs, are files of their own, called
**modules**. Linux loads the drivers for your hardware by itself. `modprobe` is for the rest.

This practice machine has no modules, and neither has a container: it uses the kernel of the machine it runs on. The output comes from an
Ubuntu 24.04 server.

## Load a module

```sh
sudo modprobe wireguard
lsmod | grep wireguard
```

```
wireguard             114688  0
curve25519_x86_64      36864  1 wireguard
libchacha20poly1305    16384  1 wireguard
…
```

`modprobe` prints nothing if all went well. `lsmod` lists what is loaded: the name, the size in bytes, how many use it, and which modules
do. `wireguard` needs others, and `modprobe` loaded them too.

What is this module, and which options does it have?

```sh
modinfo -d br_netfilter            # one line about it
modinfo -p hid_apple               # its options. Without -p or -d: everything
```

```
Linux ethernet netfilter firewall bridge
fnmode:Mode of fn key on Apple keyboards (0 = disabled, 1 = fkeyslast, 2 = fkeysfirst, [3] = auto) (uint)
…
```

## Which driver does my device use?

```sh
lspci -k
```

```
00:1f.2 SATA controller: Intel Corporation 82801IR/IO/IH (ICH9R/DO/DH) 6 port SATA Controller [AHCI mode] (rev 02)
	Subsystem: Red Hat, Inc. QEMU Virtual Machine
	Kernel driver in use: ahci
	Kernel modules: ahci
```

If your network, sound or graphics card has no line `Kernel driver in use`, no driver has taken it. (Bridges and other small parts often need
none.) `sudo dmesg` may say why, for example that a file with firmware is missing. For USB devices, `lsusb -t` shows the driver.

## Remove it

**Never remove the driver of your network card on a server that you reach over SSH.** The connection is gone at once, and only a restart or
the console of the machine brings it back.

```sh
sudo modprobe -r wireguard
```

| Message | What it means |
|---|---|
| `Module raid1 is in use.` | A disk, a program or another module uses it. `lsmod` shows the modules in the last column. Unmount or stop that first |
| `Module ext4 is builtin.` | It's a fixed part of this kernel and can't be removed |

## Load it at every start

What you load by hand is gone after a restart. Write the name into a file in `/etc/modules-load.d`. The file has to end in `.conf`:

```sh
echo br_netfilter | sudo tee /etc/modules-load.d/br_netfilter.conf
sudo systemctl restart systemd-modules-load
lsmod | grep br_netfilter
```

The second line loads it now. A name with a typing error gives no message there. `sudo journalctl -b -u systemd-modules-load` has it:
`Failed to find module 'br_netfiltr'`.

## Give it options

Options go into a file in `/etc/modprobe.d`, also with `.conf` at the end. This one makes F1 to F12 on an Apple keyboard work without the
key `fn`:

```sh
echo 'options hid_apple fnmode=2' | sudo tee /etc/modprobe.d/hid_apple.conf
sudo modprobe -r hid_apple && sudo modprobe hid_apple
cat /sys/module/hid_apple/parameters/fnmode
```

```
2
```

The options are read when the module is loaded. That's why it's removed and loaded again, in one line, because it's the driver of the
keyboard. The last line asks the kernel which value it uses. **Always look:** a mistyped option is no error for `modprobe`. Only `sudo dmesg`
has a line about it, `unknown parameter 'fnmod' ignored`.

**To keep it after a restart, write the initramfs anew.** That's a small system in one file, with its own copy of these settings, and Linux
loads the drivers for keyboards and disks from there: `sudo update-initramfs -u` on Debian and Ubuntu, `sudo dracut -f` on Fedora and Red Hat.

## Keep a module from being loaded

These lines, in `/etc/modprobe.d/no-beep.conf`, switch off the beep of the computer:

```
blacklist pcspkr
install pcspkr /bin/false
```

- **`blacklist` alone** stops Linux from loading the module by itself for a device. `sudo modprobe pcspkr` still loads it, and so does every
  other module that needs it.
- **`install … /bin/false`** runs `false` in place of loading it, so nothing can load it. Ubuntu does this too, for modules with a security
  hole.

Whoever tries it now gets `Error running install command '/bin/false' for module pcspkr`. A module that depends on it can't be loaded
either. If it's loaded already, it stays until `modprobe -r` or a restart. Write the initramfs anew here too.

**Be careful with drivers for disks and network cards.** Without them, the machine doesn't start any more, or can't be reached. To try it
for one start only, write no file, but press `e` in the [start menu](/guides/how-linux-starts/), and add `modprobe.blacklist=NAME` at the
end of the line that begins with `linux`.

## "Module not found in directory"

```
modprobe: FATAL: Module wiregard not found in directory /lib/modules/6.8.0-155-generic
```

- **A typing error**, as here. `-` and `_` mean the same in the names of modules.
- **The kernel was updated.** The old one is still running, but its modules may have been deleted. Compare `uname -r` with
  `ls /lib/modules`. If the version isn't in the list, restart.
- **The module is in another package.** On Ubuntu 24.04, the kernel for virtual machines comes without most drivers for Wi-Fi, sound and
  graphics. `sudo apt install linux-modules-extra-$(uname -r)` adds them. 26.04 has no such package any more.
- **You are in a container.** Load the module on the machine around it.

`depmod` writes the list in which `modprobe` looks up names and dependencies. Packages do that by themselves. You need `sudo depmod -a` only
after you have copied a module into `/lib/modules/…` by hand.

## Usual mistakes

- **`could not insert 'wireguard': Operation not permitted`**: `sudo` is missing.
- **`Key was rejected by service`**: Secure Boot is on, and nobody whom the computer trusts has signed this module. It happens with drivers
  from outside, such as those for NVIDIA or VirtualBox. Their packages can enrol a key: [Secure Boot](/guides/install-linux/#install-it).
- **`insmod` instead of `modprobe`.** `insmod` wants the path of the file, and doesn't load what the module needs. The error is then
  `Unknown symbol in module`.
- **`modinfo: command not found`** as an ordinary user on Debian. It's in `/usr/sbin`, where only root's shell looks. Write
  `/usr/sbin/modinfo`, or use `sudo`.
