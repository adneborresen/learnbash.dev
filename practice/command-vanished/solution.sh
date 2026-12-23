bash -ic 'echo "$PATH"'
grep -n PATH ~/.bashrc
sed -i 's|^export PATH=.*|export PATH="$PATH:$HOME/tools"|' ~/.bashrc
bash -ic 'ls; orders-today'
