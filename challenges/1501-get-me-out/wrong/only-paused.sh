# In the background, vi is paused as soon as it wants to read from the keyboard, like after Ctrl+Z.
./change-notice.sh &
until pgrep -x vi > /dev/null; do sleep 0.2; done
sleep 1
