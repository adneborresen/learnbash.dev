from=$(date -d 2023-11-17 +%s) to=$(date -d 2026-06-30 +%s)
echo $(( (to - from + 43200) / 86400 ))
