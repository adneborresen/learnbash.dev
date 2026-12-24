sudo chmod -R g+s /srv/routes
sudo find /srv/routes -type f -exec chown :drivers {} +
