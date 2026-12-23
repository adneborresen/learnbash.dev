grep -v '^\[' ~/export.log | grep -vxE 'BEGIN|END' > ~/drafts.txt
