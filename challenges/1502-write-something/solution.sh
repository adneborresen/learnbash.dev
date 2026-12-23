# The keys for vi come through a pipe, because the tests can't press them one by one.
# (vi may lose the first key from a pipe, so that one is a 0: it does nothing here.)
# \n is Enter and \033 is Esc.
{ printf '0i2027-01-14 Door does not close, Omar has been told\n\033'; sleep 2; printf ':wq\n'; } | vi ~/cold-room.txt
cat ~/cold-room.txt
