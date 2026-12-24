seq 987 1043 | grep -vxFf <(cut -d ';' -f 1 ~/invoices.txt)
