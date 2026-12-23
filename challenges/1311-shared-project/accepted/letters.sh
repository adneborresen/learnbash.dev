sudo useradd -m -s /bin/bash nadia
sudo usermod -aG fair nadia
sudo usermod -aG fair tomasz
sudo chgrp -R fair /srv/fair
sudo chmod -R u=rwX,g=rwX,o= /srv/fair
sudo find /srv/fair -type d -exec chmod g+s {} \;
sudo sed -i 's/^note=/umask 002\nnote=/' /srv/fair/new-note.sh
