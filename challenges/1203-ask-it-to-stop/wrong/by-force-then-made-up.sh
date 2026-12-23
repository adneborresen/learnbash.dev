kill -KILL "$(pgrep newsletter-send)"
rm ~/newsletter/sending.lock
tail -n 1 /var/log/newsletter.log > ~/newsletter/continue-at.txt
