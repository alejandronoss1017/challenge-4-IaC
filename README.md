# Challenge 4 - Infrastructure as Code (IaC) with Terraform

Terraform infrastructure as code project for deploying a containerized application on AWS using ECS Fargate.

## 📋 Description

This project automatically provisions a complete infrastructure on AWS that includes:

- **VPC**: Virtual Private Cloud with public and private subnets
- **ECR**: Public repository for Docker images
- **ECS Fargate**: Cluster and service for running serverless containers
- **SNS**: Notification system for application events
- **CloudWatch**: Centralized logs for monitoring
- **IAM**: Security roles and policies

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────┐
│                    AWS Account                       │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ┌───────────────────────────────────────────────┐  │
│  │  VPC (10.0.0.0/16)                            │  │
│  │                                                │  │
│  │  ┌─────────────┐      ┌─────────────┐        │  │
│  │  │  Public     │      │  Public     │        │  │
│  │  │  Subnet     │      │  Subnet     │        │  │
│  │  │  (AZ-1a)    │      │  (AZ-1b)    │        │  │
│  │  │             │      │             │        │  │
│  │  │  ┌───────┐  │      │  ┌───────┐  │        │  │
│  │  │  │ ECS   │  │      │  │ ECS   │  │        │  │
│  │  │  │ Task  │  │      │  │ Task  │  │        │  │
│  │  │  └───────┘  │      │  └───────┘  │        │  │
│  │  └─────────────┘      └─────────────┘        │  │
│  │                                                │  │
│  │  ┌─────────────┐      ┌─────────────┐        │  │
│  │  │  Private    │      │  Private    │        │  │
│  │  │  Subnet     │      │  Subnet     │        │  │
│  │  │  (AZ-1a)    │      │  (AZ-1b)    │        │  │
│  │  └─────────────┘      └─────────────┘        │  │
│  └───────────────────────────────────────────────┘  │
│                                                      │
│  ┌──────────────┐   ┌─────────────┐   ┌─────────┐  │
│  │ ECR Public   │   │ SNS Topic   │   │CloudWatch│ │
│  │ Repository   │   │             │   │  Logs    │ │
│  └──────────────┘   └─────────────┘   └─────────┘  │
│                                                      │
└─────────────────────────────────────────────────────┘
```

## 📦 Resources Created

### Networking
- **VPC** with CIDR 10.0.0.0/16
- **2 Public Subnets** (10.0.1.0/24, 10.0.2.0/24)
- **2 Private Subnets** (10.0.10.0/24, 10.0.20.0/24)
- **Internet Gateway** for public access
- **Route Tables** configured

### Compute
- **ECS Cluster** (Fargate)
- **ECS Task Definition** (configurable CPU/Memory)
- **ECS Service** (with optional auto-scaling)
- **Security Groups** for traffic control

### Container Registry
- **ECR Public Repository** for Docker images

### Notifications
- **SNS Topic** for application notifications

### Monitoring
- **CloudWatch Log Group** with 7-day retention

### Security
- **IAM Roles** for ECS Task Execution
- **IAM Roles** for ECS Tasks
- **IAM Policies** for SNS access

## 🔧 Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured
- AWS credentials with permissions to create resources
- AWS Account

### Configure AWS CLI

```bash
aws configure
# Enter:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region (us-east-1)
# - Output format (json)
```

## 📁 Project Structure

```
.
├── main.tf              # Terraform and AWS provider configuration
├── variables.tf         # Variable definitions
├── terraform.tfvars     # Variable values
├── outputs.tf           # Infrastructure outputs
├── vpc.tf              # VPC configuration
├── ecr.tf              # ECR repository
├── ecs.tf              # ECS cluster and service
├── sns_topic.tf        # SNS topic for notifications
└── README.md           # This file
```

## ⚙️ Configuration Variables

### Main Variables

| Variable | Description | Default Value |
|----------|-------------|---------------|
| `aws_region` | AWS region | `us-east-1` |
| `project_name` | Project name | `my-project` |
| `vpc_cidr` | VPC CIDR block | `10.0.0.0/16` |
| `availability_zones` | Availability zones | `["us-east-1a", "us-east-1b"]` |
| `ecs_task_cpu` | CPU units for ECS | `256` (0.25 vCPU) |
| `ecs_task_memory` | Memory for ECS (MB) | `512` |
| `container_image` | Docker image | `nginx:latest` |
| `container_port` | Container port | `80` |
| `desired_count` | Number of ECS tasks | `0` (no initial cost) |

### Customization

Edit the `terraform.tfvars` file to customize your infrastructure:

```hcl
project_name = "my-application"
aws_region   = "us-west-2"
desired_count = 1  # Change to 1 to run tasks
```

## 🚀 Usage

### 1. Initialize Terraform

```bash
terraform init
```

This command downloads the necessary providers and modules.

### 2. Review the Plan

```bash
terraform plan
```

Shows the resources that will be created without executing changes.

### 3. Apply the Infrastructure

```bash
terraform apply
```

Terraform will ask for confirmation. Type `yes` to proceed.

### 4. View Outputs

```bash
terraform output
```

Shows important information such as:
- ECS cluster ARN
- ECR repository URL
- SNS topic ARN
- Subnet and VPC IDs

## 📤 Available Outputs

| Output | Description |
|--------|-------------|
| `vpc_id` | Created VPC ID |
| `public_subnet_ids` | Public subnet IDs |
| `private_subnet_ids` | Private subnet IDs |
| `ecs_cluster_arn` | ECS cluster ARN |
| `ecs_cluster_name` | ECS cluster name |
| `ecs_service_name` | ECS service name |
| `ecr_repository_url` | ECR repository URL |
| `sns_topic_arn` | SNS topic ARN |

### Get Specific Output

```bash
terraform output ecr_repository_url
terraform output sns_topic_arn
```

## 🐳 Push Docker Image to ECR

### For Public ECR

```bash
# 1. Get the repository URL
ECR_URL=$(terraform output -raw ecr_repository_url)

# 2. Authenticate to public ECR
aws ecr-public get-login-password --region us-east-1 | docker login --username AWS --password-stdin public.ecr.aws

# 3. Build your image
docker build -t my-app .

# 4. Tag the image
docker tag my-app:latest $ECR_URL:latest

# 5. Push the image
docker push $ECR_URL:latest

# 6. Update terraform.tfvars with the new image
# container_image = "public.ecr.aws/xxx/my-project:latest"

# 7. Apply changes
terraform apply
```

## 🔄 Update Infrastructure

If you modify variables or configuration:

```bash
terraform plan   # Review changes
terraform apply  # Apply changes
```

## 🗑️ Delete Infrastructure

### View what will be deleted

```bash
terraform plan -destroy
```

### Delete all resources

```bash
terraform destroy
```

Terraform will ask for confirmation. Type `yes` to proceed.

### Deletion without confirmation

```bash
terraform destroy -auto-approve
```

⚠️ **WARNING**: This action is irreversible and will delete all resources in AWS.

### Notes on Destruction

- If you have images in ECR, you may need to delete them manually first
- CloudWatch logs will be automatically deleted
- SNS subscriptions will be deleted with the topic

## 💰 Cost Considerations

### Resources with Monthly Cost

| Resource | Estimated Cost | Note |
|---------|----------------|------|
| NAT Gateway | ~$32/month | ❌ Disabled by default |
| ECS Fargate | Variable | ⚠️ Only if `desired_count > 0` |
| VPC | Free | ✅ No charge |
| Public ECR | Free | ✅ No storage charge |
| SNS | Free (tier) | ✅ First 1M publications |
| CloudWatch Logs | ~$0.50/GB | ⚠️ Based on usage |

### Minimize Costs

1. **Keep `desired_count = 0`** when not using the application
2. **NAT Gateway disabled** (uses public subnets with public IPs)
3. **Public ECR** (no storage cost vs private ECR)
4. **Limited log retention** (7 days)

### Estimated Cost by Usage

- **Development/Testing**: ~$0-5/month (with `desired_count = 0`)
- **Basic Production**: ~$15-30/month (1 small task 24/7)
- **With NAT Gateway**: +$32/month additional

## 🛠️ Troubleshooting

### Error: AWS credentials not configured

```bash
aws configure
```

### Error: Region not available

Verify that the region in `terraform.tfvars` is valid.

### Error: Task cannot download image

Make sure:
1. The image exists in ECR or Docker Hub
2. The task execution role has permissions
3. The image is public or the task has access

### Error: Insufficient capacity

Try changing availability zones or region.

### View container logs

```bash
aws logs tail /ecs/my-project --follow
```

## 📚 Additional Resources

- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Terraform AWS Modules](https://registry.terraform.io/namespaces/terraform-aws-modules)

## 🤝 Terraform Modules Used

This project uses official community modules:

- [terraform-aws-modules/vpc/aws](https://registry.terraform.io/modules/terraform-aws-modules/vpc/aws) (~> 6.0)
- [terraform-aws-modules/ecs/aws](https://registry.terraform.io/modules/terraform-aws-modules/ecs/aws) (~> 6.0)
- [terraform-aws-modules/ecr/aws](https://registry.terraform.io/modules/terraform-aws-modules/ecr/aws) (~> 3.0)
- [terraform-aws-modules/sns/aws](https://registry.terraform.io/modules/terraform-aws-modules/sns/aws) (~> 7.0)

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## ✨ Author

Challenge 4 - Software Architecture

