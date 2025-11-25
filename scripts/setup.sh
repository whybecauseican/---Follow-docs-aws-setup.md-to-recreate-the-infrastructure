#!/bin/bash

# Initial Setup Script for AWS EC2 Instance
# Run this script on a fresh EC2 instance to set up the environment

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    log_warn "Cannot detect OS. Assuming Amazon Linux."
    OS="amazon"
fi

log_info "Detected OS: $OS"

# Update system packages
log_info "Updating system packages..."
if [ "$OS" == "amazon" ] || [ "$OS" == "rhel" ] || [ "$OS" == "centos" ]; then
    sudo yum update -y
    PACKAGE_MANAGER="yum"
elif [ "$OS" == "ubuntu" ] || [ "$OS" == "debian" ]; then
    sudo apt update && sudo apt upgrade -y
    PACKAGE_MANAGER="apt"
fi

# Install essential tools
log_info "Installing essential tools..."
if [ "$PACKAGE_MANAGER" == "yum" ]; then
    sudo yum install -y git curl wget vim htop unzip
elif [ "$PACKAGE_MANAGER" == "apt" ]; then
    sudo apt install -y git curl wget vim htop unzip
fi

# Install Node.js (if needed)
if ! command -v node &> /dev/null; then
    log_info "Installing Node.js..."
    curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
    sudo yum install -y nodejs
    # Or for Ubuntu:
    # curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    # sudo apt install -y nodejs
fi

# Install Python and pip (if needed)
if ! command -v python3 &> /dev/null; then
    log_info "Installing Python 3..."
    if [ "$PACKAGE_MANAGER" == "yum" ]; then
        sudo yum install -y python3 python3-pip
    elif [ "$PACKAGE_MANAGER" == "apt" ]; then
        sudo apt install -y python3 python3-pip python3-venv
    fi
fi

# Install PM2 for Node.js process management
if command -v npm &> /dev/null && ! command -v pm2 &> /dev/null; then
    log_info "Installing PM2..."
    sudo npm install -g pm2
fi

# Install CloudWatch agent (optional)
log_info "Setting up CloudWatch agent..."
if [ "$PACKAGE_MANAGER" == "yum" ]; then
    wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
    sudo rpm -U ./amazon-cloudwatch-agent.rpm
    rm amazon-cloudwatch-agent.rpm
elif [ "$PACKAGE_MANAGER" == "apt" ]; then
    wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
    sudo dpkg -i -E ./amazon-cloudwatch-agent.deb
    rm amazon-cloudwatch-agent.deb
fi

# Create application directory
log_info "Creating application directory..."
mkdir -p ~/myapp
cd ~/myapp

# Set up firewall (if needed)
log_info "Configuring firewall..."
if command -v firewall-cmd &> /dev/null; then
    sudo firewall-cmd --permanent --add-service=http
    sudo firewall-cmd --permanent --add-service=https
    sudo firewall-cmd --reload
fi

# Configure timezone
log_info "Setting timezone to UTC..."
sudo timedatectl set-timezone UTC

# Set up log rotation
log_info "Configuring log rotation..."
sudo tee /etc/logrotate.d/myapp > /dev/null <<EOF
/home/ec2-user/myapp/logs/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0644 ec2-user ec2-user
}
EOF

log_info "Setup completed successfully!"
log_info "Next steps:"
log_info "1. Clone your application repository"
log_info "2. Install application dependencies"
log_info "3. Configure environment variables"
log_info "4. Start your application"

