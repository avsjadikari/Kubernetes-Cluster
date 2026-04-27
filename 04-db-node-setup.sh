#!/bin/bash
# PostgreSQL 18 Setup for DB Node
# Run this on 10.10.10.160 ONLY

set -e

echo "=== PostgreSQL 18 Installation ==="

# Add PostgreSQL repository
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'

# Import repository signing key
curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/postgresql.gpg

# Install PostgreSQL 18
sudo apt-get update
sudo apt-get install -y postgresql-18 postgresql-contrib-18 postgresql-client-18

# Enable and start PostgreSQL
sudo systemctl enable postgresql
sudo systemctl start postgresql

# Configure PostgreSQL to listen on all interfaces
sudo sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/18/main/postgresql.conf

# Configure client authentication
echo "host    all             all             10.10.10.0/24            scram-sha-256" | sudo tee -a /etc/postgresql/18/main/pg_hba.conf

# Restart PostgreSQL to apply changes
sudo systemctl restart postgresql

# Set password for postgres user
echo "Setting up postgres user password..."
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres_password';"

echo ""
echo "=== PostgreSQL 18 Installation Complete ==="
echo "PostgreSQL is running on port 5432"
echo "Default username: postgres"
echo "Remember to change the default password!"
echo ""
echo "To access PostgreSQL:"
echo "  sudo -u postgres psql"
