# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p notes "$EXPECTED"
# 40 delivery notes. The route has 24 of them, in the order of the stops.
awk '
  { name[NR] = $0 }
  END {
    split("desk lamp,wool blanket,tea pot,shoe rack,bath mat,wall clock,bread knife,paper tray", item, ",")
    split("Mill Lane,Harbour Street,Station Road,Orchard Close,Bridge Street", street, ",")
    for (i = 0; i < 40; i++) {
      file = "notes/" 4700 + i * 3 ".txt"
      note[i] = sprintf("Delivery note %d\nFor: %s, %d %s\n%d x %s\n", 4700 + i * 3, name[i % NR + 1] (i < NR ? "" : " (2nd parcel)"), i * 17 % 90 + 1, street[i % 5 + 1], i % 3 + 1, item[i % 8 + 1])
      if (i % 4 == 1) note[i] = note[i] "Ring twice, the bell is weak.\n"
      printf "%s\n", note[i] > file
      close(file)
    }
    for (stop = 0; stop < 24; stop++) {
      i = (stop * 27 + 14) % 40
      print "notes/" 4700 + i * 3 ".txt" > "route.txt"
      printf "%s\n", note[i] > "/run/learnbash/expected/print.txt"
    }
  }' <<'EOF'
Amina Yusuf
Tomasz Zielinski
Mei-Ling Chen
Oluwaseun Adebayo
Francesca Conti
Ravi Pillai
Siobhan Byrne
Kerstin Holm
Mehmet Aydin
Lucia Romero
Nam Tran
Pavel Horak
Zanele Mokoena
Henrik Dahl
Yuki Tanaka
Beatriz Lopes
George Papadakis
Fatou Diallo
Ivana Petrova
Samuel Mwangi
Clara Weber
Rashid Karimi
Noor Bakker
Ewan MacLeod
Leila Mansour
Diego Fuentes
EOF
keep route.txt
fix_owner
