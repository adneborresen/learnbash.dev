sed -i 's|^export PATH=.*|export PATH="$PATH:tools"|' ~/.bashrc
bash -ic orders-today
