#!/bin/bash
set -xe

# Update system
dnf update -y || yum update -y

# Create 1GB swap to help with Strapi installs
fallocate -l 1G /swapfile || dd if=/dev/zero of=/swapfile bs=1M count=1024
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile swap swap defaults 0 0' >> /etc/fstab

# Basic tools
dnf install -y git tmux

# Install Node.js 20 (Strapi v5 requires Node >= 20)
curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
dnf install -y nodejs

# Install yarn globally (optional but nice)
npm install -g yarn
