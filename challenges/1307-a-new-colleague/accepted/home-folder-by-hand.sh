sudo useradd -s /bin/bash -G service aylin
sudo mkdir /home/aylin
sudo chown aylin:aylin /home/aylin
sudo usermod --append --groups service oscar
