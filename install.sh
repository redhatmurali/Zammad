#!/bin/bash
set -e

echo "======================================================"
echo "     Zammad One-Click Installation (No Prompts)"
echo "======================================================"

# Update system
apt update -y
apt upgrade -y

# Install dependencies
apt install -y gnupg2 curl wget apt-transport-https ca-certificates software-properties-common

echo "=== Adding Elasticsearch repository ==="
wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | apt-key add -
echo "deb https://artifacts.elastic.co/packages/7.x/apt stable main" \
  | tee /etc/apt/sources.list.d/elastic-7.x.list

echo "=== Adding Zammad repository ==="
wget -qO- https://dl.packager.io/srv/zammad/zammad/key | apt-key add -
wget -O /etc/apt/sources.list.d/zammad.list \
  https://dl.packager.io/srv/zammad/zammad/stable/installer/ubuntu/$(lsb_release -rs).repo

# Update list
apt update -y

echo "=== Installing Elasticsearch ==="
apt install -y elasticsearch

# Enable & start Elasticsearch
systemctl enable elasticsearch
systemctl start elasticsearch

echo "=== Installing Zammad ==="
apt install -y zammad

# Enable Zammad on boot
systemctl enable zammad
systemctl start zammad

echo "=== Configuring NGINX ==="
apt install -y nginx

# Create Zammad Nginx config
cat >/etc/nginx/sites-available/zammad.conf <<EOF
server {
    listen 80;
    server_name _;

    root /opt/zammad/public;

    client_max_body_size 50M;

    location / {
        proxy_pass http://127.0.0.1:3000/;
        proxy_set_header Host \$http_host;
        proxy_set_header X-Forwarded-Host \$http_host;
        proxy_set_header X-Forwarded-Server \$http_host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }
}
EOF

# Enable site (force overwrite if exists)
ln -sf /etc/nginx/sites-available/zammad.conf /etc/nginx/sites-enabled/zammad.conf

# Remove default site
rm -f /etc/nginx/sites-enabled/default

# Restart nginx
systemctl restart nginx

echo "======================================================"
echo "   ✅ Zammad installation complete!"
echo "   Open your browser: http://YOUR_SERVER_IP"
echo "======================================================"
