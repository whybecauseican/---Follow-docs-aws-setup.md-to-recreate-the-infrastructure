# AWS Cloud Infrastructure Project

## 📋 Project Overview

This project demonstrates a production-ready AWS infrastructure setup, showcasing skills in cloud architecture, DevOps practices, and scalable system design. The project includes automated deployment, monitoring, and security best practices.

## 🏗️ Architecture

### Infrastructure Components

- **EC2 Instances**: Application servers running the main application
- **Security Groups**: Configured firewall rules for secure access
- **IAM Roles**: Proper access management and permissions
- **VPC Configuration**: Network isolation and routing
- **Load Balancing**: (Optional) For high availability
- **Auto Scaling**: (Optional) For dynamic resource management

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                         Internet                         │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │   Security Group      │
         │   (Port 22, 80, 443)  │
         └───────────┬───────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │      EC2 Instance     │
         │   (Application Server)│
         └───────────┬───────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │   Application Stack   │
         │  (Web Server/API/etc) │
         └───────────────────────┘
```

## 🚀 Features

- ✅ Secure EC2 instance configuration
- ✅ Automated deployment scripts
- ✅ Environment-based configuration
- ✅ Monitoring and logging setup
- ✅ Backup and disaster recovery planning
- ✅ Cost optimization strategies

## 🛠️ Technology Stack

- **Cloud Provider**: Amazon Web Services (AWS)
- **Compute**: EC2 (Ubuntu/Amazon Linux)
- **Infrastructure as Code**: Terraform / CloudFormation (optional)
- **Configuration Management**: Ansible / Shell scripts
- **Monitoring**: CloudWatch
- **Version Control**: Git / GitHub

## 📦 Project Structure

```
AWSProject/
├── README.md                 # This file
├── docs/                     # Documentation
│   ├── aws-setup.md         # AWS setup guide
│   ├── deployment.md        # Deployment instructions
│   └── architecture.md      # Architecture details
├── scripts/                  # Deployment and utility scripts
│   ├── deploy.sh            # Deployment script
│   └── setup.sh             # Initial setup script
├── config/                   # Configuration files
│   └── environment.example  # Environment variables template
└── simplified-app/          # Simplified version of the application
    └── README.md            # Application documentation
```

## 🔧 Setup Instructions

### Prerequisites

- AWS Account with appropriate permissions
- AWS CLI installed and configured
- SSH client for EC2 access
- Basic knowledge of Linux commands

### AWS Setup

1. **Create EC2 Instance**
   ```bash
   # Launch EC2 instance via AWS Console or CLI
   aws ec2 run-instances \
     --image-id ami-xxxxxxxxx \
     --instance-type t2.micro \
     --key-name your-key-pair \
     --security-group-ids sg-xxxxxxxxx
   ```

2. **Configure Security Groups**
   - Allow SSH (port 22) from your IP
   - Allow HTTP (port 80) from anywhere (if web app)
   - Allow HTTPS (port 443) from anywhere (if web app)

3. **Set up IAM Roles**
   - Create IAM role with necessary permissions
   - Attach role to EC2 instance

4. **Configure Network**
   - Set up VPC and subnets
   - Configure route tables
   - Set up internet gateway

### Local Setup

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd AWSProject
   ```

2. Configure environment variables:
   ```bash
   cp config/environment.example config/environment
   # Edit config/environment with your values
   ```

3. Run setup script:
   ```bash
   chmod +x scripts/setup.sh
   ./scripts/setup.sh
   ```

### Deployment

```bash
# Make deployment script executable
chmod +x scripts/deploy.sh

# Deploy to AWS
./scripts/deploy.sh
```

## 📝 Configuration

### Environment Variables

Create a `config/environment` file with the following variables:

```bash
AWS_REGION=us-east-1
EC2_INSTANCE_ID=i-xxxxxxxxx
EC2_USER=ubuntu  # or ec2-user for Amazon Linux
APP_ENV=production
```

## 🔒 Security Best Practices

- ✅ Use IAM roles instead of access keys when possible
- ✅ Restrict security group rules to minimum required access
- ✅ Enable CloudTrail for audit logging
- ✅ Use encrypted EBS volumes
- ✅ Regular security updates and patches
- ✅ Implement least privilege access

## 📊 Monitoring

- CloudWatch metrics for EC2 instances
- CloudWatch Logs for application logs
- CloudWatch Alarms for critical metrics
- Cost monitoring via AWS Cost Explorer

## 💰 Cost Optimization

- Use appropriate instance types (t2.micro for development)
- Implement auto-scaling to match demand
- Use reserved instances for predictable workloads
- Clean up unused resources regularly
- Monitor and optimize data transfer costs

## 🐛 Troubleshooting

### Common Issues

1. **Cannot connect to EC2 instance**
   - Check security group rules
   - Verify key pair permissions (chmod 400)
   - Check instance status in AWS Console

2. **Application not accessible**
   - Verify security group allows HTTP/HTTPS
   - Check application logs
   - Verify application is running on correct port

## 📚 Additional Resources

- [AWS Documentation](https://docs.aws.amazon.com/)
- [EC2 User Guide](https://docs.aws.amazon.com/ec2/)
- [Security Best Practices](https://aws.amazon.com/security/security-resources/)

## 🎯 Future Enhancements

- [ ] Implement CI/CD pipeline with GitHub Actions
- [ ] Add RDS database for data persistence
- [ ] Set up CloudFront CDN for static assets
- [ ] Implement auto-scaling groups
- [ ] Add multi-AZ deployment for high availability
- [ ] Set up Elastic Load Balancer
- [ ] Implement infrastructure as code with Terraform

## 👤 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🙏 Acknowledgments

- AWS for providing cloud infrastructure
- Open source community for tools and resources

---

**Note**: This is a portfolio project demonstrating AWS cloud infrastructure skills. The original production environment has been terminated, but this repository serves as documentation and includes a simplified rebuild of the project.

