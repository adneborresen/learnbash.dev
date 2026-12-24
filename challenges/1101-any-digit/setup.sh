# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 120 vehicles, each in and out. KV48TR is the only plate that fits KV[0-9][0-9].R;
# four more fit KV...R, because they have a letter in place of a digit.
awk 'BEGIN {
  srand(1101)
  abc = "ABCDEFGHJKLMNPRSTVWXYZ"
  for (i = 1; i <= 120; i++) {
    # Everyone else: two letters (never KV), two characters, two letters.
    a = substr(abc, int(rand() * 9) + 11, 1) substr(abc, int(rand() * 17) + 1, 1)
    b = (i % 4 == 1) ? substr(abc, int(rand() * 22) + 1, 1) : int(rand() * 10)
    c = (i % 7 == 2) ? substr(abc, int(rand() * 22) + 1, 1) : int(rand() * 10)
    d = substr(abc, int(rand() * 22) + 1, 1) substr(abc, int(rand() * 22) + 1, 1)
    plate[i] = a b c d
  }
  n = split("7 KV31MB,16 KVA8TR,24 KW48TR,33 KV48TK,41 KVXMLR,52 KV90RS,60 VK48TR,69 KV4BTR,78 KV17HL,85 KV48RT,94 KVS5NR,103 KV63PA,113 KV48TR", s, ",")
  for (i = 1; i <= n; i++) { split(s[i], p, " "); plate[p[1]] = p[2] }
  for (i = 1; i <= 122; i++) {
    t = 330 + i * 9 + int(rand() * 4)
    if (i <= 120) printf "%02d:%02d in  %s\n", int(t / 60), t % 60, plate[i]
    t += 4
    if (i > 2) printf "%02d:%02d out %s\n", int(t / 60), t % 60, plate[i - 2]
  }
}' > gate.log
fix_owner
