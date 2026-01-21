#!/bin/bash
sudo apt update
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx     

# Verify Nginx installation
sudo systemctl status nginx
echo "Nginx installation completed."

# Adjust firewall to allow HTTP traffic
sudo ufw allow 'Nginx HTTP'

echo "Firewall adjusted to allow HTTP traffic."

# End of script

echo "<h1>Welcome to Nginx Server</h1>" | sudo tee /var/www/html/index.html
