# The tests type whole lines and can't press Ctrl+Z, which this challenge teaches.
# A second process pauses the command in front instead: for the shell, that is the same.
(sleep 2; pkill -TSTP print-labels) & ./print-labels.sh <<< 2
jobs
bg
jobs
