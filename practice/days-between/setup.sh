# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
# Set the clock to Central European Time. This machine has no time zone files, so write one:
# two headers (an old and a new form), one change long ago, and the rule for summer time.
z='\0\0\0\0'
printf %b "TZif2$z$z$z\0\0\0$z$z$z$z\0\0\0\1\0\0\0\1$z\0\0\0" \
  "TZif2$z$z$z\0\0\0$z$z$z\0\0\0\1\0\0\0\1\0\0\0\4" '\xff\xff\xff\xff\x80\0\0\0' '\0' '\0\0\x0e\x10\0\0' 'CET\0' \
  '\nCET-1CEST,M3.5.0,M10.5.0/3\n' > /etc/localtime
