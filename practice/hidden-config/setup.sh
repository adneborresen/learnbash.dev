# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p old-home/.labels-cache old-home/invoices
cat > old-home/.labels.conf <<'EOF'
# Written by the label printer program. Your own settings.
printer = warehouse-2
paper = 100x150
copies = 2
logo = yes
EOF
cat > old-home/labels.conf <<'EOF'
# A sample. The program doesn't read this file.
printer = NAME-OF-YOUR-PRINTER
paper = 100x150
copies = 1
logo = no
EOF
printf 'label 20411: printed\nlabel 20412: printed\n' > old-home/.labels-cache/last-run.txt
printf 'Old computer, switched off in November.\nNothing important here, I think.\n' > old-home/notes.txt
printf 'Invoice 981: paid\n' > old-home/invoices/981.txt
printf 'cd invoices\nls\nlabels --test\n' > old-home/.bash_history
printf 'set tabsize 4\n' > old-home/.nanorc
cat > old-home/.bashrc <<'EOF'
# .bashrc of the old computer
PS1='old> '
alias ll='ls -l'
EOF
keep old-home .bashrc .bash_profile
fix_owner
