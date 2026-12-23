# shellcheck shell=bash
# Helpers for challenge setup scripts (setup.sh). Source with:
#   . /usr/local/lib/learnbash/setup-lib.sh
# Setup runs as root with /root as the current directory.
set -eu
umask 022
export LEARNER_HOME=/home/learner
# Only root can look in here: reference copies for the checker.
export EXPECTED=/run/learnbash/expected
mkdir -p "$EXPECTED"

# Gives everything in the learner's home back to the learner. Call this at
# the end of every setup script that creates files there.
fix_owner() { chown -R learner:learner "$LEARNER_HOME"; }

# keep FILE...: saves a reference copy (path relative to the home folder) that
# the checker compares with, see `unchanged` in check-lib.sh.
keep() {
  local file
  for file in "$@"; do
    mkdir -p "$EXPECTED/$(dirname "$file")"
    cp -a "$LEARNER_HOME/$file" "$EXPECTED/$file"
  done
}

# Lets the learner use sudo in this challenge (without a password: there is
# nobody to protect this machine from). Elsewhere sudo refuses.
allow_sudo() {
  printf 'learner ALL=(ALL:ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/learner
  chmod 440 /etc/sudoers.d/learner
}

# host_names NAME...: extra names for this machine, as if they were servers.
host_names() { printf '127.0.0.1 %s\n' "$@" >> /etc/hosts; }

# start_web_server DIR PORT: serves the files in DIR at http://localhost:PORT/.
# Executable scripts in DIR/cgi-bin/ run as CGI programs.
start_web_server() { busybox-extras httpd -p "127.0.0.1:$2" -u nobody -h "$1"; }

# start_ssh_server: accepts SSH logins (keys and passwords) on port 22.
start_ssh_server() { dropbear -p 127.0.0.1:22 -r /etc/dropbear/dropbear_ed25519_host_key; }

# start_cron: runs crontabs, like the cron service of a server.
start_cron() { crond; }
