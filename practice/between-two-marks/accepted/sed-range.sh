sed -n '/^BEGIN$/,/^END$/ { /^BEGIN$/d; /^END$/d; p }' ~/export.log > ~/drafts.txt
