sleep 30 | ./change-notice.sh &
until pgrep -x vi > /dev/null; do sleep 0.2; done
