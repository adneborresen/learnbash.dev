# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
cat >> /etc/passwd <<'EOF'
lucia:x:1001:1001:Lucia Ferrante:/home/lucia:/bin/bash
tomasz:x:1002:1002:Tomasz Baran:/home/tomasz:/bin/bash
pavel:x:1003:1003:Pavel Dvorak:/home/pavel:/bin/bash
EOF
cat >> /etc/group <<'EOF'
lucia:x:1001:
tomasz:x:1002:
pavel:x:1003:
stock:x:1101:tomasz,pavel
photos:x:1102:lucia,tomasz
fair:x:1103:lucia
EOF
mkdir /home/{lucia,tomasz,pavel}
chown lucia:lucia /home/lucia
chown tomasz:tomasz /home/tomasz
chown pavel:pavel /home/pavel

mkdir -p /srv/fair/{notes,plans/posters} "$EXPECTED"
cd /srv/fair || exit 1
printf 'stand 1,200\nposters 180\nvan 95\n' > budget.txt
printf 'lucia: The stand has two sockets. We need an extension lead.\n' > notes/electricity.txt
printf 'tomasz: Two nights, three rooms, from 12 March.\n' > notes/hotel.txt
printf 'Stand 214 is 4 m wide and 3 m deep.\nThe counter goes to the left.\n' > "plans/stand 214.txt"
printf 'Poster 1: the blue mug, A1.\n' > plans/posters/list.txt
cat > new-note.sh <<'EOF'
#!/bin/bash
# Leaves the others a note. If there is one with this name already, the text is added.
#   /srv/fair/new-note.sh hall "The hall opens at 7."
note=/srv/fair/notes/$1.txt
echo "$(whoami): $2" >> "$note"
EOF
cat budget.txt notes/*.txt "plans/stand 214.txt" plans/posters/list.txt > "$EXPECTED/files"
chown lucia:lucia notes/electricity.txt "plans/stand 214.txt"
chown tomasz:tomasz notes notes/hotel.txt
chown -R lucia:photos plans/posters
chmod 600 "plans/stand 214.txt"
chmod 640 notes/hotel.txt
chmod 750 plans/posters
chmod 755 new-note.sh
