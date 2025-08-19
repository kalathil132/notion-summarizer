# ☁️ AWS Cloud Deployment Guide

This guide shows you how to deploy your Notion Article Summarizer to AWS using serverless architecture.

## 🏗️ **Architecture Overview**

```
EventBridge (Every 4 hours)
        ↓
    Lambda Function
        ↓
    Notion API + OpenAI API
        ↓
    Update Notion Database
```

## 🎯 **Benefits of AWS Deployment**

- **🚀 Serverless**: No servers to manage
- **💰 Cost-effective**: Pay only for execution time
- **🔒 Secure**: IAM roles and environment variables
- **📊 Scalable**: Handles any number of articles
- **⏰ Reliable**: AWS EventBridge ensures consistent scheduling
- **📝 Monitored**: CloudWatch logs and metrics

## 📋 **Prerequisites**

### **1. AWS Account Setup**
- [Create AWS Account](https://aws.amazon.com/account/)
- [Install AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [Configure AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-quickstart.html)

### **2. Development Tools**
- [Install Terraform](https://developer.hashicorp.com/terraform/downloads)
- Python 3.11+ (for local testing)
- Git (for version control)

### **3. API Keys**
- Notion Integration Token
- OpenAI API Key
- Notion Database ID

## 🚀 **Quick Deployment**

### **Option 1: Automated Deployment (Recommended)**

#### **Windows (PowerShell)**
```powershell
# Run as Administrator
.\deploy_to_aws.ps1
```

#### **Linux/Mac (Bash)**
```bash
# Make executable and run
chmod +x deploy_to_aws.sh
./deploy_to_aws.sh
```

### **Option 2: Manual Deployment**

#### **Step 1: Configure AWS Credentials**
```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and region
```

#### **Step 2: Create Configuration File**
```bash
# Edit terraform.tfvars with your values
notion_token = "your_actual_token"
notion_database_id = "your_actual_database_id"
openai_api_key = "your_actual_openai_key"
```

#### **Step 3: Deploy Infrastructure**
```bash
terraform init
terraform plan
terraform apply
```

## 📁 **File Structure**

```
notion-summarizer/
├── aws_lambda_deployment.py    # Lambda function code
├── aws_deployment.tf           # Terraform infrastructure
├── deploy_to_aws.sh            # Linux/Mac deployment script
├── deploy_to_aws.ps1           # Windows deployment script
├── terraform.tfvars            # Configuration (create this)
└── lambda_package/             # Created during deployment
```

## 🔧 **Configuration Options**

### **Environment Variables**
```hcl
# In terraform.tfvars
aws_region = "us-east-1"           # AWS region
lambda_timeout = 300               # Function timeout (seconds)
lambda_memory_size = 512          # Memory allocation (MB)
```

### **Schedule Customization**
```hcl
# In aws_deployment.tf, modify this line:
schedule_expression = "rate(4 hours)"

# Other options:
# "rate(1 hour)"     - Every hour
# "rate(6 hours)"    - Every 6 hours
# "rate(1 day)"      - Daily
# "cron(0 9 * * ? *)" - Daily at 9 AM UTC
```

## 💰 **Cost Estimation**

### **Lambda Costs**
- **Free Tier**: 1M requests/month + 400,000 GB-seconds/month
- **Beyond Free Tier**: $0.20 per 1M requests + $0.0000166667 per GB-second
- **Typical Monthly Cost**: $0.50 - $2.00 (depending on article volume)

### **Other Services**
- **EventBridge**: Free for basic rules
- **CloudWatch Logs**: Free for first 5GB/month
- **S3**: Free for first 5GB/month

## 🔍 **Monitoring & Debugging**

### **CloudWatch Logs**
```bash
# View logs in real-time
aws logs tail /aws/lambda/notion-summarizer --follow

# Search logs
aws logs filter-log-events \
  --log-group-name /aws/lambda/notion-summarizer \
  --filter-pattern "ERROR"
```

### **Lambda Metrics**
- **Invocation Count**: Number of executions
- **Duration**: Execution time
- **Error Rate**: Failed executions
- **Throttles**: Rate limiting events

### **Manual Testing**
```bash
# Test Lambda function locally
aws lambda invoke \
  --function-name notion-summarizer \
  --payload '{}' \
  response.json

# View response
cat response.json
```

## 🚨 **Troubleshooting**

### **Common Issues**

#### **1. Lambda Timeout**
```hcl
# Increase timeout in terraform.tfvars
lambda_timeout = 600  # 10 minutes
```

#### **2. Memory Issues**
```hcl
# Increase memory allocation
lambda_memory_size = 1024  # 1GB
```

#### **3. Package Size Too Large**
```bash
# Clean up unnecessary files
cd lambda_package
find . -name "*.pyc" -delete
find . -name "__pycache__" -type d -exec rm -rf {} +
```

#### **4. Permission Errors**
```bash
# Check IAM roles
aws iam get-role --role-name notion-summarizer-lambda-role

# Verify Lambda execution role
aws lambda get-function --function-name notion-summarizer
```

### **Debugging Steps**

1. **Check CloudWatch Logs** for error messages
2. **Verify Environment Variables** are set correctly
3. **Test API Keys** manually
4. **Check Network Access** (VPC settings if applicable)
5. **Monitor API Rate Limits** (OpenAI, Notion)

## 🔄 **Updates & Maintenance**

### **Update Lambda Code**
```bash
# Modify aws_lambda_deployment.py
# Re-run deployment script
.\deploy_to_aws.ps1  # Windows
./deploy_to_aws.sh   # Linux/Mac
```

### **Update Dependencies**
```bash
# Modify requirements.txt in lambda_package/
# Re-run deployment script
```

### **Infrastructure Changes**
```bash
# Modify aws_deployment.tf
terraform plan
terraform apply
```

## 🗑️ **Cleanup & Removal**

### **Remove All Resources**
```bash
terraform destroy
```

### **Remove Specific Resources**
```bash
# Remove only Lambda function
terraform destroy -target=aws_lambda_function.notion_summarizer

# Remove only EventBridge rule
terraform destroy -target=aws_cloudwatch_event_rule.lambda_schedule
```

## 🔐 **Security Best Practices**

### **IAM Policies**
- **Principle of Least Privilege**: Only necessary permissions
- **Environment Variables**: Store sensitive data securely
- **VPC Configuration**: Restrict network access if needed

### **API Key Management**
- **AWS Secrets Manager**: Store API keys securely
- **Environment Variables**: Use Lambda environment variables
- **Rotation**: Regularly rotate API keys

### **Network Security**
- **VPC**: Isolate Lambda in private subnets if needed
- **Security Groups**: Restrict inbound/outbound traffic
- **WAF**: Web Application Firewall for additional protection

## 📚 **Additional Resources**

- [AWS Lambda Documentation](https://docs.aws.amazon.com/lambda/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [EventBridge Schedules](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-create-rule-schedule.html)
- [CloudWatch Logs](https://docs.aws.amazon.com/cloudwatch/latest/logs/)

## 🎉 **Success!**

After deployment, your Notion Article Summarizer will:
- ✅ Run automatically every 4 hours
- ✅ Process both HTML and PDF articles
- ✅ Generate summaries using OpenAI
- ✅ Update your Notion database
- ✅ Log all activities to CloudWatch
- ✅ Scale automatically based on demand

Monitor your function in the AWS Console and enjoy hands-free article summarization! 🚀


