# shellcheck disable=SC2045
cd ~/manuals
for f in $(ls); do mv -- $f ${f// /-}; done
