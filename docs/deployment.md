# Deployment Guide

## Overview

This document describes the deployment process for the application on AWS EC2.

## Pre-Deployment Checklist

- [ ] AWS EC2 instance is running
- [ ] Security groups are configured correctly
- [ ] SSH access is working
- [ ] Application code is ready
- [ ] Environment variables are configured
- [ ] Dependencies are documented

## Deployment Methods

### Method 1: Manual Deployment via SSH

1. **Connect to EC2 Instance**
   ```bash
   ssh -i your-key.pem ec2-user@<EC2_PUBLIC_IP>
   ```

2. **Clone Repository**
   ```bash
   cd /home/ec2-user
   git clone https://github.com/yourusername/AWSProject.git
   cd AWSProject
   ```

3. **Install Dependencies**
   ```bash
   # Example for Node.js application
   curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
   source ~/.bashrc
   nvm install node
   npm install
   
   # Or for Python application
   python3 -m venv venv
   source venv/bin/activate
   pip install -r requirements.txt
   ```

4. **Configure Environment**
   ```bash
   cp config/environment.example config/environment
   nano config/environment
   # Edit with your values
   ```

5. **Start Application**
   ```bash
   # Example commands (adjust based on your app)
   npm start
   # or
   python app.py
   # or
   gunicorn app:app
   ```

### Method 2: Automated Deployment Script

Use the provided deployment script:

```bash
# From local machine
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

The script will:
1. Connect to EC2 instance
2. Pull latest code
3. Install/update dependencies
4. Restart application
5. Verify deployment

### Method 3: CI/CD Pipeline (Future Enhancement)

Set up GitHub Actions or AWS CodePipeline for automated deployments.

## Application-Specific Deployment

### Web Application (Node.js/Express)

```bash
# Install Node.js
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install -y nodejs

# Install PM2 for process management
sudo npm install -g pm2

# Deploy application
cd /path/to/app
npm install
pm2 start app.js
pm2 save
pm2 startup  # To start on system boot
```

### Python Web Application (Flask/Django)

```bash
# Install Python and pip
sudo yum install -y python3 python3-pip

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run with Gunicorn
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:8000 app:app

# Or use systemd service
sudo nano /etc/systemd/system/myapp.service
```

Example systemd service file:
```ini
[Unit]
Description=My Python Application
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/myapp
Environment="PATH=/home/ec2-user/myapp/venv/bin"
ExecStart=/home/ec2-user/myapp/venv/bin/gunicorn -w 4 -b 0.0.0.0:8000 app:app

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable myapp
sudo systemctl start myapp
sudo systemctl status myapp
```

### Static Website

```bash
# Install Nginx
sudo yum install -y nginx

# Configure Nginx
sudo nano /etc/nginx/conf.d/myapp.conf
```

Example Nginx config:
```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    root /home/ec2-user/myapp/public;
    index index.html;
    
    location / {
        try_files $uri $uri/ =404;
    }
}
```

```bash
# Start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

## Environment Configuration

### Setting Environment Variables

```bash
# For systemd service
sudo nano /etc/systemd/system/myapp.service
# Add Environment variables in [Service] section

# For shell scripts
export DATABASE_URL="postgresql://..."
export API_KEY="your-api-key"
export NODE_ENV="production"
```

### Using AWS Systems Manager Parameter Store

```bash
# Store secrets securely
aws ssm put-parameter \
  --name "/myapp/database-url" \
  --value "postgresql://..." \
  --type "SecureString" \
  --region us-east-1

# Retrieve in application
aws ssm get-parameter \
  --name "/myapp/database-url" \
  --with-decryption \
  --region us-east-1
```

## Database Setup (If Applicable)

### RDS PostgreSQL/MySQL

1. Create RDS instance via AWS Console
2. Note endpoint and credentials
3. Update application configuration
4. Run migrations:
   ```bash
   python manage.py migrate  # Django
   # or
   npm run migrate  # Node.js
   ```

### Local Database (Not Recommended for Production)

```bash
# Install PostgreSQL
sudo yum install -y postgresql postgresql-server
sudo postgresql-setup initdb
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

## SSL/TLS Setup (HTTPS)

### Using Let's Encrypt (Free)

```bash
# Install Certbot
sudo yum install -y certbot python3-certbot-nginx

# Obtain certificate
sudo certbot --nginx -d your-domain.com

# Auto-renewal (already configured)
sudo certbot renew --dry-run
```

### Using AWS Certificate Manager + Load Balancer

1. Request certificate in ACM
2. Create Application Load Balancer
3. Attach certificate to HTTPS listener
4. Point domain to load balancer

## Monitoring and Logging

### CloudWatch Logs

```bash
# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
sudo rpm -U ./amazon-cloudwatch-agent.rpm

# Configure
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-config-wizard
```

### Application Logs

```bash
# View application logs
pm2 logs  # For PM2
# or
sudo journalctl -u myapp -f  # For systemd
# or
tail -f /var/log/nginx/access.log  # For Nginx
```

## Rollback Procedure

If deployment fails:

1. **Stop Current Version**
   ```bash
   pm2 stop all
   # or
   sudo systemctl stop myapp
   ```

2. **Revert to Previous Version**
   ```bash
   git checkout <previous-commit-hash>
   # Reinstall dependencies if needed
   # Restart application
   ```

3. **Or Use Backup**
   ```bash
   # Restore from backup
   cp -r /backup/myapp /home/ec2-user/myapp
   # Restart application
   ```

## Health Checks

After deployment, verify:

```bash
# Check if application is running
curl http://localhost:8000/health
# or
curl http://<EC2_PUBLIC_IP>/health

# Check process status
pm2 status
# or
sudo systemctl status myapp

# Check logs for errors
pm2 logs
# or
sudo journalctl -u myapp -n 50
```

## Post-Deployment Tasks

- [ ] Verify application is accessible
- [ ] Check application logs for errors
- [ ] Monitor CloudWatch metrics
- [ ] Test critical functionality
- [ ] Update documentation if needed
- [ ] Notify team of deployment

## Troubleshooting

### Application Won't Start
- Check logs: `pm2 logs` or `journalctl -u myapp`
- Verify environment variables
- Check port availability: `sudo netstat -tlnp`
- Verify dependencies are installed

### 502 Bad Gateway
- Application might not be running
- Check application logs
- Verify Nginx configuration
- Check security group rules

### High Memory Usage
- Monitor with `htop` or `free -h`
- Optimize application code
- Consider upgrading instance type
- Implement caching

## Best Practices

1. **Always test in staging first**
2. **Use version control for all code**
3. **Keep deployment scripts in repository**
4. **Document all manual steps**
5. **Set up monitoring before deployment**
6. **Have rollback plan ready**
7. **Deploy during low-traffic periods**
8. **Notify users of maintenance windows**

## Automation Ideas

- GitHub Actions for CI/CD
- AWS CodePipeline for automated deployments
- Ansible playbooks for configuration management
- Terraform for infrastructure as code
- Docker containers for consistent environments

