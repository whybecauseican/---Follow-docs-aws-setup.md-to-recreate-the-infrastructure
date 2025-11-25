#!/bin/bash

# Deployment Script for AWS EC2
# This script automates the deployment process to EC2 instance

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration (should be in environment file)
EC2_HOST="${EC2_HOST:-}"
EC2_USER="${EC2_USER:-ec2-user}"
KEY_FILE="${KEY_FILE:-~/.ssh/your-key.pem}"
APP_DIR="${APP_DIR:-/home/ec2-user/myapp}"

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if [ -z "$EC2_HOST" ]; then
        log_error "EC2_HOST environment variable is not set"
        exit 1
    fi
    
    if [ ! -f "$KEY_FILE" ]; then
        log_error "Key file not found: $KEY_FILE"
        exit 1
    fi
    
    # Check SSH access
    log_info "Testing SSH connection..."
    if ! ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no "$EC2_USER@$EC2_HOST" "echo 'Connection successful'" > /dev/null 2>&1; then
        log_error "Cannot connect to EC2 instance. Please check your credentials and security group settings."
        exit 1
    fi
    
    log_info "Prerequisites check passed"
}

# Deploy application
deploy() {
    log_info "Starting deployment to $EC2_HOST..."
    
    # Create deployment package (if needed)
    log_info "Preparing deployment package..."
    
    # Copy files to EC2
    log_info "Copying files to EC2 instance..."
    rsync -avz --exclude 'node_modules' --exclude '.git' \
        -e "ssh -i $KEY_FILE -o StrictHostKeyChecking=no" \
        ./ "$EC2_USER@$EC2_HOST:$APP_DIR/"
    
    # Run deployment commands on remote server
    log_info "Running deployment commands on remote server..."
    ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no "$EC2_USER@$EC2_HOST" << 'ENDSSH'
        set -e
        cd /home/ec2-user/myapp
        
        # Pull latest code (if using git)
        # git pull origin main
        
        # Install/update dependencies
        if [ -f "package.json" ]; then
            echo "Installing Node.js dependencies..."
            npm install --production
        fi
        
        if [ -f "requirements.txt" ]; then
            echo "Installing Python dependencies..."
            source venv/bin/activate || python3 -m venv venv && source venv/bin/activate
            pip install -r requirements.txt
        fi
        
        # Run database migrations (if applicable)
        # python manage.py migrate
        # npm run migrate
        
        # Restart application
        if command -v pm2 &> /dev/null; then
            echo "Restarting application with PM2..."
            pm2 restart all || pm2 start ecosystem.config.js
        elif systemctl is-active --quiet myapp; then
            echo "Restarting application with systemd..."
            sudo systemctl restart myapp
        else
            echo "Please start your application manually"
        fi
        
        echo "Deployment completed successfully"
ENDSSH
    
    log_info "Deployment completed!"
}

# Health check
health_check() {
    log_info "Performing health check..."
    
    # Wait a bit for application to start
    sleep 5
    
    # Check if application is responding
    if curl -f "http://$EC2_HOST/health" > /dev/null 2>&1; then
        log_info "Health check passed!"
    else
        log_warn "Health check failed. Please verify application is running."
    fi
}

# Main execution
main() {
    log_info "=== AWS EC2 Deployment Script ==="
    check_prerequisites
    deploy
    health_check
    log_info "=== Deployment Complete ==="
}

# Run main function
main

