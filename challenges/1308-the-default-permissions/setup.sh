# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p mailbox applications/thursday
cat > save-applications.sh <<'EOF'
#!/bin/bash
# Saves the job applications in ~/mailbox as plain text, in a folder for the day:
#   ./save-applications.sh friday
folder=~/applications/$1
mkdir -p "$folder"

for mail in ~/mailbox/*.eml; do
  name=${mail##*/}
  ~/plain-text.sh "$mail" > "$folder/${name%.eml}.txt"
done
EOF
cat > plain-text.sh <<'EOF'
#!/bin/bash
# Prints a mail without its first part, the technical lines up to the first empty one.
sed '1,/^$/d' "$1"
EOF
mail() { printf 'From: %s\nSubject: Driver\nX-Spam-Score: %s\n\n%s\n' "$1" "$2" "$3"; }
mail "vesna@mail.example" 0.1 "Vesna Horvat, born 3 May 1991. I drove a school bus for six years and earn 2,450 a month." > "mailbox/vesna horvat.eml"
mail "kwabena@mail.example" 0.3 "Kwabena Asante, born 17 January 1986. Licence for lorries up to 7.5 t. I earn 2,700 now." > mailbox/kwabena.eml
mail "ruth@mail.example" 0.0 "Ruth Feldmann, born 9 August 2001. I live at 14 Mill Lane and can start at once." > mailbox/ruth.eml
printf 'Tevita Fonua, born 22 June 1979. I deliver newspapers at the moment, for 1,900 a month.\n' > applications/thursday/tevita.txt
mkdir applications/friday
for name in "vesna horvat" kwabena ruth; do sed '1,/^$/d' "mailbox/$name.eml" > "applications/friday/$name.txt"; done
keep plain-text.sh
fix_owner
chmod 755 save-applications.sh plain-text.sh
chmod 700 mailbox applications/thursday
chmod 600 mailbox/*.eml applications/thursday/*
