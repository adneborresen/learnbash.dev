# The keys for vi come through a pipe, because the tests can't press them one by one.
# (vi may lose the first key from a pipe, so that one is a 0: it does nothing here.)
printf '0/Comet\nnnn:%%s/Comet Parcels/Lark Parcels/g\n:wq\n' | vi ~/website/delivery.txt
grep Lark ~/website/delivery.txt
grep Comet ~/website/delivery.txt
