cd ~
du -sh catalogue
tar -czf catalogue.tar.gz catalogue
ls -lh catalogue.tar.gz
tar -tzf catalogue.tar.gz | head -n 5
