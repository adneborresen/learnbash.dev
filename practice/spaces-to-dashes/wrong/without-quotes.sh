cd ~/manuals
for f in $(ls); do mv -- $f ${f// /-}; done
