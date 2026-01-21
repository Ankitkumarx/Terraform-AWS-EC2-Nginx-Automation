# Terraform AWS EC2 Nginx Automation

This Terraform project automates the deployment of AWS EC2 instances with Nginx web server installation and configuration.

## Overview

This infrastructure-as-code project provisions:
- **2 AWS EC2 instances** (t3.micro) with automated Nginx installation
- **Security Group** with SSH and HTTP access configured
- **AWS Key Pair** for secure SSH access to instances
- **Default VPC** networking setup

## Prerequisites

Before running this project, ensure you have:
- [Terraform](https://www.terraform.io/downloads) installed (v1.0 or higher)
- [AWS CLI](https://aws.amazon.com/cli/) installed and configured
- AWS credentials configured locally
- SSH key pair files (`terra-key-ec2` and `terra-key-ec2.pub`) in the project directory

## Project Structure

```
.
├── main.tf                 # Main infrastructure configuration
├── variables.tf            # Variable definitions and defaults
├── outputs.tf              # Output values (instance IPs and DNS)
├── providers.tf            # AWS provider configuration
├── install_nginx.sh        # User data script for Nginx setup
├── terra-key-ec2           # Private SSH key (keep secure)
├── terra-key-ec2.pub       # Public SSH key
└── terraform.tfstate       # Terraform state file
```

## Configuration Details

### EC2 Instances
- **Count**: 2 instances (twst-1 and twst-2)
- **Instance Type**: t3.micro (configurable)
- **Storage**: 15 GB gp3 volume (configurable)
- **AMI**: Ubuntu 20.04 LTS (ami-0f5fcdfbd140e4ab7)

### Security Group
- **Inbound SSH**: Port 22 (restricted to 0.0.0.0/0 - consider restricting in production)
- **Inbound HTTP**: Port 80 (for Nginx web server)
- **Outbound**: All traffic allowed

### Nginx Installation
The `install_nginx.sh` script automatically:
- Updates package lists
- Installs Nginx
- Starts and enables Nginx service
- Configures firewall rules
- Creates a welcome page

## Variables

| Variable | Default | Type | Description |
|----------|---------|------|-------------|
| `ec2_instance_type` | t3.micro | string | EC2 instance type |
| `ec2_root_storage_size` | 15 | number | Root volume size in GB |
| `ec2_ami_id` | ami-0f5fcdfbd140e4ab7 | string | Ubuntu AMI ID |

## Outputs

The project outputs the following information after deployment:
- `ec2_public_ip`: List of public IP addresses for both instances
- `ec2_public_dns`: List of public DNS names for both instances
- `ec2_private_ip`: List of private IP addresses for both instances

## Usage

### 1. Initialize Terraform
```bash
terraform init
```

### 2. Review the Plan
```bash
terraform plan
```

### 3. Apply the Configuration
```bash
terraform apply
```

### 4. Access Your Instances
```bash
# SSH into instance using the private key
ssh -i terra-key-ec2 ubuntu@<PUBLIC_IP>

# Visit Nginx in browser
http://<PUBLIC_IP>
```

### 5. Destroy Resources (when done)
```bash
terraform destroy
```

## Security Considerations

⚠️ **Important Security Notes:**
- The private key (`terra-key-ec2`) should never be committed to version control. Add it to `.gitignore`
- The security group allows SSH access from anywhere (0.0.0.0/0). In production, restrict this to your IP
- Terraform state files contain sensitive information. Store them securely and consider using remote state
- Use AWS IAM roles and policies to limit permissions

## Connecting to Instances

After deployment, use the output public IP or DNS to connect:

```bash
ssh -i terra-key-ec2 ubuntu@<PUBLIC_IP>
```

Or access Nginx via your browser:
```
http://<PUBLIC_IP>
```

## Troubleshooting

**Terraform apply fails with SSH key error:**
- Ensure `terra-key-ec2.pub` exists in the project directory
- Verify the file paths are correct

**Cannot connect via SSH:**
- Verify security group allows port 22 inbound
- Check that you're using the correct private key file
- Ensure the key file has proper permissions: `chmod 400 terra-key-ec2`

**Nginx not accessible:**
- Verify HTTP port 80 is open in security group
- Check Nginx status inside the instance: `sudo systemctl status nginx`
- Review cloud-init logs: `cat /var/log/cloud-init-output.log`

## Cost Estimation

This deployment uses AWS free tier eligible services (t3.micro). However, standard AWS charges apply outside the free tier period.

## Next Steps

- Modify `variables.tf` to customize instance count, type, or storage
- Update security group rules for production deployments
- Implement remote state using S3 and DynamoDB
- Add monitoring and logging with CloudWatch
- Create Terraform workspaces for multi-environment deployments

## License

This project is provided as-is for educational purposes.

## Support

For issues or questions:
1. Review AWS and Terraform documentation
2. Check Terraform logs: `TF_LOG=debug terraform apply`
3. Verify AWS credentials and permissions
