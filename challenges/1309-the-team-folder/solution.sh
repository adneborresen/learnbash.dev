sudo ls -l /srv/routes
sudo chmod g+s /srv/routes
sudo chown -R :drivers /srv/routes
echo test | sudo tee /srv/routes/test.txt
sudo ls -la /srv/routes
sudo rm /srv/routes/test.txt
