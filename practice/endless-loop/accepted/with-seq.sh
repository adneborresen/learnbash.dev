pkill make-labels
sed -i -e 's/^while .*/for number in $(seq "$1" "$2"); do/' -e '/^  number=/d' -e '/^number=/d' make-labels.sh
./make-labels.sh 1001 1040 && rm make-labels.log
