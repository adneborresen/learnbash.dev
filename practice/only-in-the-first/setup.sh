# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Codes that contain each other (LM-41, LM-410), and one with a dot that also matches another as
# a pattern (PA-1.5, PA-125).
cat > website.txt <<'EOF'
KT-1107
LM-410
PA-125
GD-3302
BT-2204
OF-521
KT-1112
LV-5507
PA-1.5
TS-300-L
GD-3310
LM-41
ST-4405
BT-2209
KT-1131
TS-300
OF-507
GD-3325
ST-4420
LV-5512
EOF
cat > warehouse.txt <<'EOF'
BT-2204
BT-2209
ST-4405
GD-3310
LM-41
KT-1131
LV-5512
KT-1107
PA-1.5
ST-4411
OF-507
GD-3302
TS-300
LV-5520
LM-415
KT-1112
ST-4420
GD-3318
EOF
keep website.txt warehouse.txt
comm -23 <(sort website.txt) <(sort warehouse.txt) > "$EXPECTED/sold-out.txt"
fix_owner
