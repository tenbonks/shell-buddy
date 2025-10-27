#!/bin/bash
set -euo pipefail

# === Configurable variables ===
NODE_VERSION="20"   # LTS Node version
PHP_VERSION="8.2"   # One version behind latest (8.3 is current latest)
DB_ROOT_PASS="changeme"  # Replace with secure password

echo "=== Updating system ==="
apt update && apt upgrade -y

echo "=== Installing base packages ==="
apt install -y curl wget git unzip software-properties-common ca-certificates lsb-release apt-transport-https ufw

echo "=== Installing Nginx ==="
apt install -y nginx
systemctl enable nginx
systemctl start nginx

echo "=== Installing MySQL/MariaDB ==="
# Choose one: MariaDB (lighter) or MySQL
apt install -y mariadb-server mariadb-client
systemctl enable mariadb
systemctl start mariadb

# Secure installation (non-interactive)
mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASS'; FLUSH PRIVILEGES;"

echo "=== Installing PHP $PHP_VERSION ==="
add-apt-repository ppa:ondrej/php -y
apt update
apt install -y php$PHP_VERSION php$PHP_VERSION-cli php$PHP_VERSION-fpm php$PHP_VERSION-mysql \
               php$PHP_VERSION-curl php$PHP_VERSION-xml php$PHP_VERSION-mbstring php$PHP_VERSION-zip

systemctl enable php$PHP_VERSION-fpm
systemctl start php$PHP_VERSION-fpm

echo "=== Installing Node.js v$NODE_VERSION ==="
curl -fsSL https://deb.nodesource.com/setup_$NODE_VERSION.x | bash -
apt install -y nodejs build-essential

echo "=== Installing Certbot for SSL ==="
apt install -y certbot python3-certbot-nginx

echo "=== Configuring firewall (UFW) ==="
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

echo "=== LEMP stack with Node.js and dependencies installed successfully ==="
