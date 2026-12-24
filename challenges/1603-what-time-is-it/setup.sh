# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > mail.txt <<'EOF'
From: Northgate Hosting <service@northgate.example>
To: the shop
Subject: Your website will be offline for one hour

Dear customer,

we are going to replace the machine that your website runs on.

    Start:  04/03/2027, 21:30 UTC
    End:    04/03/2027, 22:30 UTC

There is nothing you need to do.

Regards from Leeds
Northgate Hosting
EOF
fix_owner
