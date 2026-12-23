#!/bin/bash
# A real Ubuntu server for trying what the machine of the site can't show: systemd,
# disks, firewalls, restarts. It runs in an emulator inside a container, so all it
# needs is Docker. It's slow (a start takes one to five minutes), and only as real as
# an emulated machine can be.
#
#   server-lab.sh start [VERSION]    start it: 24.04 (the usual one) or 26.04. Stopped before? Then it goes on with its disks
#                                    (LAB_MEMORY: its memory in MB, 1536 if you say nothing)
#   server-lab.sh run [COMMAND]      run a command as ada, or the lines of standard input; sudo asks for no password
#   server-lab.sh wait               wait until it answers again, after a restart
#   server-lab.sh console [LINES]    the end of its console, for example what the start says
#   server-lab.sh type TEXT          type a line at the console (log in as ada or root, the password is the same word)
#   server-lab.sh monitor COMMAND    a command for the emulator: "block_resize b 2G" (sda; c is sdb), "system_reset"
#   server-lab.sh stop               switch it off, and keep its disks
#   server-lab.sh remove             switch it off, and delete its disks
#
# LAB_NAME=two gives you a second one. Two empty disks of 1 GB are built in, sda and sdb;
# the system is on vda, and the small vdb holds its first settings. The files are in
# build/server-lab: what you write on the disks takes up space there.
set -euo pipefail

name=${LAB_NAME:-one}
image=learnbash-server-lab
box=$image-$name
root=$(cd "$(dirname "$0")/.." && pwd)/build/server-lab
dir=$root/$name

usage() {
  sed -n '7,15s/^# //p' "$0"
  exit "${1:-0}"
}

fail() {
  echo "server-lab: $*" >&2
  exit 1
}

in_box() { docker exec -i "$box" "$@"; }

is_running() { [ "$(docker inspect -f '{{.State.Running}}' "$box" 2> /dev/null)" = true ]; }

# Hands on standard input: "run 'cat > file' < file" copies a file. Whoever has nothing to say gives it /dev/null.
by_ssh() {
  # The time limit is inside the box. Outside, it would end only "docker exec", and leave ssh behind.
  in_box timeout "${LAB_TIMEOUT:-300}" ssh -i /lab/key -p 2222 -o LogLevel=ERROR \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=30 ada@127.0.0.1 "$@"
}

wait_for_it() {
  local end=$((SECONDS + 1800))
  while ((SECONDS < end)); do
    sleep 3
    if ! is_running; then
      docker logs --tail 5 "$box" >&2 2>&1 || true
      fail "it isn't running"
    fi
    if LAB_TIMEOUT=40 by_ssh true < /dev/null 2> /dev/null; then
      # "degraded" means that some service failed. That's no reason to stop here.
      LAB_TIMEOUT=900 by_ssh 'cloud-init status --wait > /dev/null 2>&1; systemctl is-system-running --wait; uptime' < /dev/null || true
      return
    fi
  done
  fail "no answer after 30 minutes. Look at: $0 console"
}

# The image of the emulator, the system's disk from Ubuntu, and a key to log in.
prepare() {
  local version=$1 code file base url
  case $version in
    24.04) code=noble ;;
    26.04) code=resolute ;;
    *) fail "version $version isn't known here: 24.04 or 26.04" ;;
  esac
  mkdir -p "$dir"
  echo "$version" > "$dir/version"
  if ! docker image inspect "$image" > /dev/null 2>&1; then
    echo "Building the emulator ..." >&2
    docker build -q -t "$image" - > /dev/null << 'END'
FROM ubuntu:24.04
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends \
  qemu-system-x86 qemu-utils cloud-image-utils openssh-client python3 > /dev/null
END
  fi
  file=ubuntu-$version-server-cloudimg-amd64.img
  base=$root/$file
  url=https://cloud-images.ubuntu.com/releases/$code/release
  if [ ! -f "$base" ]; then
    echo "Downloading Ubuntu $version (about 600 to 900 MB) ..." >&2
    curl -fsS -o "$base.part" "$url/$file"
    (cd "$root" && curl -fsS "$url/SHA256SUMS" | sed -n "s/ \*$file\$/  $file.part/p" | sha256sum -c --quiet -) ||
      fail "the download is damaged: $base.part"
    mv "$base.part" "$base"
  fi
  [ -f "$root/key" ] || docker run --rm -v "$root":/lab "$image" ssh-keygen -q -t ed25519 -N '' -C lab -f /lab/key
  cat > "$dir/user-data" << END
#cloud-config
hostname: web01
ssh_pwauth: false
users:
  - name: ada
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: false
    ssh_authorized_keys: ["$(cat "$root/key.pub")"]
chpasswd:
  expire: false
  users:
    - {name: ada, password: ada, type: text}
    - {name: root, password: root, type: text}
runcmd:
  - systemctl disable --now apt-daily.timer apt-daily-upgrade.timer unattended-upgrades
END
  echo "instance-id: $name" > "$dir/meta-data"
  docker run --rm -v "$root":/lab -w "/lab/$name" "$image" sh -ec "
    cloud-localds seed.img user-data meta-data
    qemu-img create -q -f qcow2 -b '../$file' -F qcow2 system.img 10G
    qemu-img create -q -f qcow2 sda.img 1G
    qemu-img create -q -f qcow2 sdb.img 1G"
}

start() {
  local version
  if [ -f "$dir/system.img" ]; then
    version=$(cat "$dir/version" 2> /dev/null) || version=24.04
    [ "${1:-$version}" = "$version" ] || fail "'$name' has Ubuntu $version. Take another LAB_NAME for $1, or remove this one first"
  else
    prepare "${1:-24.04}"
  fi
  if is_running; then
    echo "It's running already." >&2
    wait_for_it
    return
  fi
  docker rm "$box" > /dev/null 2>&1 || true
  docker run -d --name "$box" -v "$root":/lab -w "/lab/$name" "$image" sh -ec "
    rm -f serial.sock monitor.sock
    exec qemu-system-x86_64 -M q35 -cpu max -smp 2 -m ${LAB_MEMORY:-1536} -accel tcg,thread=multi -display none \
      -chardev socket,id=s,path=serial.sock,server=on,wait=off,logfile=console.log -serial chardev:s \
      -monitor unix:monitor.sock,server=on,wait=off \
      -drive file=system.img,if=none,id=a -device virtio-blk-pci,drive=a,bootindex=1 \
      -device virtio-scsi-pci -drive file=sda.img,if=none,id=b -device scsi-hd,drive=b \
      -drive file=sdb.img,if=none,id=c -device scsi-hd,drive=c \
      -drive file=seed.img,format=raw,if=virtio,readonly=on \
      -netdev user,id=n,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=n" > /dev/null
  wait_for_it
}

# Sends a line to one of the emulator's sockets and prints what comes back.
send() {
  in_box python3 -c '
import socket, sys, time
s = socket.socket(socket.AF_UNIX)
s.connect(sys.argv[1])
time.sleep(0.3)
s.sendall(sys.argv[2].encode())
time.sleep(1)
if sys.argv[1] == "monitor.sock":
    # it repeats the command letter by letter; the answer comes after the last of these
    print(s.recv(99999).decode().rsplit("\x1b[K", 1)[-1].replace("(qemu) ", "").strip())' "$1" "$2"
}

console() {
  tail -n "${1:-30}" "$dir/console.log" | tr -d '\r' | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g'
}

[ $# -gt 0 ] || usage 2
action=$1
shift
case $action in
  start) start "$@" ;;
  run)
    if [ $# -gt 0 ]; then
      by_ssh "$@"
    else
      # shellcheck disable=SC2016 # $f belongs to the shell on the server
      by_ssh 'f=$(mktemp) && cat > "$f" && bash "$f"'
    fi
    ;;
  wait) wait_for_it ;;
  console) console "$@" ;;
  type)
    send serial.sock "$*"$'\r'
    sleep 2
    console 15
    ;;
  monitor) send monitor.sock "$*"$'\n' ;;
  stop)
    LAB_TIMEOUT=60 by_ssh 'sudo systemctl poweroff' < /dev/null > /dev/null 2>&1 || true
    timeout 180 docker wait "$box" > /dev/null 2>&1 || true
    docker rm -f "$box" > /dev/null 2>&1 || true
    ;;
  remove)
    docker rm -f "$box" > /dev/null 2>&1 || true
    if [ -d "$dir" ]; then docker run --rm -v "$root":/lab "$image" rm -r "/lab/$name"; fi
    ;;
  -h | --help | help) usage ;;
  *) usage 2 >&2 ;;
esac
