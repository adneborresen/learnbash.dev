{ printf '%-18s %9s\n' Supplier Amount; while IFS=, read -r name _ _ amount; do printf '%-18s %9.2f\n' "$name" "$amount"; done < <(tail -n +2 ~/invoices.csv); } > ~/report.txt
