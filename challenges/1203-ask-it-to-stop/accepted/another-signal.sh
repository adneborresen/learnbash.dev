ps aux | grep newsletter
kill -INT "$(pgrep -x newsletter-send)"
