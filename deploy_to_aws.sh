#!/bin/bash

# AWS Deployment Script for Notion Article Summarizer
# This script packages and deploys the Lambda function to AWS

set -e

echo "🚀 Starting AWS deployment for Notion Article Summarizer..."

# Check if required tools are installed
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform is required but not installed. Please install Terraform first."; exit 1; }
command -v aws >/dev/null 2>&1 || { echo "❌ AWS CLI is required but not installed. Please install AWS CLI first."; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "❌ Python 3 is required but not installed."; exit 1; }

# Configuration
PROJECT_NAME="notion-summarizer"
LAMBDA_PACKAGE_DIR="lambda_package"
PYTHON_VERSION="3.11"

echo "📦 Creating Lambda deployment package..."

# Create Lambda package directory
rm -rf $LAMBDA_PACKAGE_DIR
mkdir -p $LAMBDA_PACKAGE_DIR

# Copy Lambda function code
cp aws_lambda_deployment.py $LAMBDA_PACKAGE_DIR/

# Create requirements.txt for Lambda (minimal dependencies)
cat > $LAMBDA_PACKAGE_DIR/requirements.txt << EOF
notion-client==2.3.0
openai==1.3.7
requests==2.31.0
beautifulsoup4==4.12.2
PyPDF2==3.0.1
httpx==0.27.2
pydantic==2.11.7
EOF

# Install dependencies in the package directory
echo "📥 Installing Python dependencies..."
cd $LAMBDA_PACKAGE_DIR
python3 -m pip install -r requirements.txt -t . --platform manylinux2014_x86_64 --only-binary=:all:
cd ..

# Remove unnecessary files to reduce package size
echo "🧹 Cleaning up package..."
cd $LAMBDA_PACKAGE_DIR
find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
find . -type d -name "*.dist-info" -exec rm -rf {} + 2>/dev/null || true
find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
find . -type f -name "*.pyc" -delete 2>/dev/null || true
cd ..

echo "✅ Lambda package created successfully!"

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    echo "⚠️  terraform.tfvars not found. Creating template..."
    cat > terraform.tfvars << EOF
# AWS Configuration
aws_region = "us-east-1"

# Notion Configuration
notion_token = "your_notion_integration_token_here"
notion_database_id = "your_database_id_here"

# OpenAI Configuration
openai_api_key = "your_openai_api_key_here"
EOF
    echo "📝 Please edit terraform.tfvars with your actual values before continuing."
    echo "   Then run this script again."
    exit 1
fi

# Initialize Terraform
echo "🔧 Initializing Terraform..."
terraform init

# Plan deployment
echo "📋 Planning Terraform deployment..."
terraform plan -out=tfplan

# Confirm deployment
echo ""
echo "⚠️  This will create AWS resources that may incur costs."
read -p "Do you want to proceed with the deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled."
    exit 1
fi

# Apply deployment
echo "🚀 Deploying to AWS..."
terraform apply tfplan

# Clean up
rm -f tfplan

echo ""
echo "🎉 Deployment completed successfully!"
echo ""
echo "📊 Resources created:"
echo "   - Lambda function: $(terraform output -raw lambda_function_name)"
echo "   - CloudWatch logs: $(terraform output -raw cloudwatch_log_group)"
echo "   - EventBridge rule: $(terraform output -raw eventbridge_rule_arn)"
echo ""
echo "🔍 Monitor your function:"
echo "   - Logs: https://console.aws.amazon.com/cloudwatch/home#logsV2:log-groups/$(terraform output -raw cloudwatch_log_group)"
echo "   - Lambda: https://console.aws.amazon.com/lambda/home#/functions/$(terraform output -raw lambda_function_name)"
echo ""
echo "⏰ Your summarizer will now run automatically every 4 hours!"
echo "💡 To test manually, you can invoke the Lambda function from the AWS Console."


