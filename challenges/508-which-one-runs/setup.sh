# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > /usr/local/bin/grep <<'EOF'
#!/bin/bash
# So that nobody misses an error again. -- Piotr
exec /bin/grep -i "$@"
EOF
chmod 755 /usr/local/bin/grep
cat > shop.log <<'EOF'
08:00:02 INFO shop started
08:04:17 ERROR payment service not reachable
08:04:31 INFO payment retry, last error: timeout
08:05:02 INFO payment service back
08:41:50 WARN error rate above 1 percent
09:12:09 ERROR stock service not reachable
09:12:40 INFO stock retry, last error: timeout
09:13:05 INFO stock service back
10:30:00 INFO nightly export finished without error
11:02:44 ERROR stock service not reachable
11:03:10 INFO stock service back
EOF
fix_owner
