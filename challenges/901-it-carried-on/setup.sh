# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir labels-to-print
for n in 2204 2205 2206; do echo "Parcel $n" > "labels-to-print/$n.txt"; done
echo "Baltic Tea Import, Riga, +371 67 000 114" > suppliers.txt
echo "Mon Ines, Tue Kofi, Wed Ines, Thu Marta, Fri Kofi" > rota.txt
echo "Order more tape on Thursday" > notes.txt
cat > clear-labels.sh <<'EOF'
#!/bin/bash
# Throws away the labels that were printed today.
cd ~/label-queue
rm *.txt
echo "Label queue is empty."
EOF
chmod 755 clear-labels.sh
fix_owner
