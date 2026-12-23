# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir tickets
awk 'BEGIN {
  srand(11)
  names = split("Ana Lima|Goran|Ifeoma|Lars|Minh|Zofia", name, "|")
  split("12 9 31 0 104 7", open)
  topics = split("return|broken mug|late parcel|invoice|wrong colour|gift card|delivery date|kettle lid", topic, "|")
  number = 5100
  for (i = 1; i <= names; i++) {
    file = "tickets/" name[i] ".txt"
    left = open[i]
    lines = open[i] + 3 + int(rand() * 9)
    for (j = lines; j > 0; j--) {
      is_open = rand() * j < left
      if (is_open) left--
      printf "%s;%d;%s\n", is_open ? "open" : "closed", ++number, topic[1 + int(rand() * topics)] > file
    }
    close(file)
  }
}'
cat > workload.sh <<'EOF'
#!/bin/bash
cd ~/tickets
for file in *.txt; do
  open=$(grep "^open;" "$file" | wc -l)
  echo "$open ${file%.txt}" > ~/workload.txt
done
EOF
chmod 755 workload.sh
echo "7 Zofia" > workload.txt
fix_owner
