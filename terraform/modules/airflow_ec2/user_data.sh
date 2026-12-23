#!/bin/bash
# Runs ONCE, as root, on the instance's first boot (via cloud-init).
set -euxo pipefail

# 1. Log everything for troubleshooting
exec > /var/log/user-data.log 2>&1

# 2. Install Docker (Amazon Linux 2023 uses the dnf package manager)
dnf install -y docker

# 3. Start Docker now, and on every boot
systemctl enable --now docker

# Let ec2-user run docker without sudo
usermod -aG docker ec2-user

# 4. Install the Docker Compose plugin (ARM build)
mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-aarch64" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# 5. Add a 2 GB swap file (overflow memory for a 4 GB machine)
fallocate -l 2G /swapfile
chmod 600 /swapfile            # only root may read/write it
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab   # keep swap after reboots

echo "user-data finished"