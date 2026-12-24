cat > ~/save-applications.sh <<'EOF'
#!/bin/bash
# Saves the job applications in ~/mailbox as plain text, in a folder for the day:
#   ./save-applications.sh friday
umask 077
folder=~/applications/$1
mkdir -p "$folder"

for mail in ~/mailbox/*.eml; do
  name=${mail##*/}
  ~/plain-text.sh "$mail" > "$folder/${name%.eml}.txt"
done
EOF
./save-applications.sh saturday
ls -lR ~/applications
