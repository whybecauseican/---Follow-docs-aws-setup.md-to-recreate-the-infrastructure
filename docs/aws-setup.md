# AWS Setup Documentation

## Overview

This document provides detailed instructions for setting up the AWS infrastructure for this project.

## Prerequisites

- Active AWS Account
- AWS CLI installed (`aws --version`)
- AWS credentials configured (`aws configure`)
- Basic understanding of EC2, VPC, and Security Groups

## Step-by-Step Setup Guide

### 1. Create VPC and Networking

#### Option A: Use Default VPC (Quick Start)
- AWS provides a default VPC in each region
- Suitable for development and testing

#### Option B: Create Custom VPC (Production)
```bash
# Create VPC
aws ec2 create-vpc --cidr-block 10.0.0.0/16 --region us-east-1

# Create Internet Gateway
aws ec2 create-internet-gateway --region us-east-1

# Attach Internet Gateway to VPC
aws ec2 attach-internet-gateway \
  --internet-gateway-id igw-xxxxxxxxx \
  --vpc-id vpc-xxxxxxxxx \
  --region us-east-1

# Create Public Subnet
aws ec2 create-subnet \
  --vpc-id vpc-xxxxxxxxx \
  --cidr-block 10.0.1.0/24 \
  --availability-zone us-east-1a \
  --region us-east-1

# Create Route Table
aws ec2 create-route-table --vpc-id vpc-xxxxxxxxx --region us-east-1

# Add route to Internet Gateway
aws ec2 create-route \
  --route-table-id rtb-xxxxxxxxx \
  --destination-cidr-block 0.0.0.0/0 \
  --gateway-id igw-xxxxxxxxx \
  --region us-east-1
```

### 2. Create Security Group

```bash
# Create Security Group
aws ec2 create-security-group \
  --group-name my-app-sg \
  --description "Security group for application server" \
  --vpc-id vpc-xxxxxxxxx \
  --region us-east-1

# Allow SSH (port 22) - Replace 0.0.0.0/0 with your IP for better security
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxxxxxx \
  --protocol tcp \
  --port 22 \
  --cidr 0.0.0.0/0 \
  --region us-east-1

# Allow HTTP (port 80)
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxxxxxx \
  --protocol tcp \
  --port 80 \
  --cidr 0.0.0.0/0 \
  --region us-east-1

# Allow HTTPS (port 443)
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxxxxxx \
  --protocol tcp \
  --port 443 \
  --cidr 0.0.0.0/0 \
  --region us-east-1
```

### 3. Create Key Pair

```bash
# Generate key pair
aws ec2 create-key-pair \
  --key-name my-app-key \
  --query 'KeyMaterial' \
  --output text > my-app-key.pem

# Set proper permissions
chmod 400 my-app-key.pem
```

**Important**: Save the `.pem` file securely. You cannot retrieve it again if lost.

### 4. Launch EC2 Instance

#### Via AWS Console:
1. Go to EC2 Dashboard
2. Click "Launch Instance"
3. Choose Amazon Linux 2 or Ubuntu Server
4. Select instance type (t2.micro for free tier)
5. Configure instance:
   - Select VPC and subnet
   - Enable auto-assign public IP
6. Add storage (default 8GB is fine)
7. Configure security group (use the one created above)
8. Review and launch
9. Select or create key pair

#### Via AWS CLI:
```bash
# Get latest Amazon Linux 2 AMI ID
AMI_ID=$(aws ec2 describe-images \
  --owners amazon \
  --filters "Name=name,Values=amzn2-ami-hvm-*-x86_64-gp2" \
            "Name=state,Values=available" \
  --query "Images | sort_by(@, &CreationDate) | [-1].ImageId" \
  --output text \
  --region us-east-1)

# Launch instance
aws ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type t2.micro \
  --key-name my-app-key \
  --security-group-ids sg-xxxxxxxxx \
  --subnet-id subnet-xxxxxxxxx \
  --associate-public-ip-address \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=MyAppServer}]' \
  --region us-east-1
```

### 5. Connect to EC2 Instance

```bash
# Get public IP from AWS Console or CLI
aws ec2 describe-instances \
  --instance-ids i-xxxxxxxxx \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text \
  --region us-east-1

# SSH into instance (Amazon Linux)
ssh -i my-app-key.pem ec2-user@<PUBLIC_IP>

# SSH into instance (Ubuntu)
ssh -i my-app-key.pem ubuntu@<PUBLIC_IP>
```

### 6. Initial Server Setup

Once connected to the instance:

```bash
# Update system packages
sudo yum update -y  # Amazon Linux
# or
sudo apt update && sudo apt upgrade -y  # Ubuntu

# Install essential tools
sudo yum install -y git curl wget  # Amazon Linux
# or
sudo apt install -y git curl wget  # Ubuntu

# Install application dependencies
# (Add your specific requirements here)
```

### 7. Configure IAM Roles (Optional but Recommended)

Instead of using access keys, use IAM roles:

1. Create IAM Role:
   - Go to IAM Console
   - Create role → EC2
   - Attach policies (e.g., S3ReadOnlyAccess, CloudWatchFullAccess)
   - Name the role (e.g., `EC2-AppRole`)

2. Attach Role to Instance:
   ```bash
   aws ec2 associate-iam-instance-profile \
     --instance-id i-xxxxxxxxx \
     --iam-instance-profile Name=EC2-AppRole \
     --region us-east-1
   ```

### 8. Set Up CloudWatch Monitoring

```bash
# Install CloudWatch agent (if needed)
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
sudo rpm -U ./amazon-cloudwatch-agent.rpm

# Configure CloudWatch agent
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-config-wizard
```

### 9. Configure Application

```bash
# Clone your application repository
git clone <your-repo-url>
cd <your-app-directory>

# Install dependencies
# (Add your specific installation commands)

# Configure environment variables
nano .env
# Add your configuration

# Start application
# (Add your specific start commands)
```

## Security Checklist

- [ ] Security group rules are restrictive (only necessary ports)
- [ ] SSH access limited to specific IP (if possible)
- [ ] IAM roles used instead of access keys
- [ ] Key pair file has correct permissions (400)
- [ ] Regular security updates scheduled
- [ ] CloudTrail enabled for audit logging
- [ ] EBS volumes encrypted (if storing sensitive data)

## Cost Optimization Tips

1. **Use Free Tier**: t2.micro instances are free for 12 months (new accounts)
2. **Stop Instances**: Stop instances when not in use to save costs
3. **Monitor Usage**: Set up billing alerts in AWS Console
4. **Clean Up**: Delete unused resources regularly
5. **Reserved Instances**: For predictable workloads, consider reserved instances

## Troubleshooting

### Cannot Connect via SSH
- Verify security group allows port 22 from your IP
- Check key pair permissions: `chmod 400 my-app-key.pem`
- Verify instance is running and has public IP
- Check route table has route to internet gateway

### Application Not Accessible
- Verify security group allows HTTP/HTTPS (ports 80/443)
- Check application is running: `sudo netstat -tlnp`
- Verify firewall rules on instance
- Check application logs

### High Costs
- Review CloudWatch metrics
- Check for unused resources
- Consider stopping instances during non-business hours
- Review data transfer costs

## Cleanup

To avoid charges, delete resources when done:

```bash
# Terminate instance
aws ec2 terminate-instances --instance-ids i-xxxxxxxxx --region us-east-1

# Delete security group (after instance terminated)
aws ec2 delete-security-group --group-id sg-xxxxxxxxx --region us-east-1

# Delete key pair
aws ec2 delete-key-pair --key-name my-app-key --region us-east-1

# Delete VPC resources (if custom VPC)
# Delete route table associations
# Delete subnets
# Detach and delete internet gateway
# Delete VPC
```

## Additional Resources

- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [AWS Security Best Practices](https://aws.amazon.com/security/security-resources/)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

