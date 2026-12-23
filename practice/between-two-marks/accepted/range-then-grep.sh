sed -n '/^BEGIN$/,/^END$/p' ~/export.log | grep -vxE 'BEGIN|END' > ~/drafts.txt
