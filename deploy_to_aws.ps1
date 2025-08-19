# AWS Deployment Script for Notion Article Summarizer (Windows)
# This script packages and deploys the Lambda function to AWS

param(
    [string]$AwsRegion = "us-east-1",
    [string]$ProjectName = "notion-summarizer"
)

# Error handling
$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting AWS deployment for Notion Article Summarizer..." -ForegroundColor Green

# Check if required tools are installed
try {
    $terraformVersion = terraform version 2>&1
    Write-Host "✅ Terraform found: $($terraformVersion[0])" -ForegroundColor Green
} catch {
    Write-Host "❌ Terraform is required but not installed. Please install Terraform first." -ForegroundColor Red
    exit 1
}

try {
    $awsVersion = aws --version 2>&1
    Write-Host "✅ AWS CLI found: $awsVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ AWS CLI is required but not installed. Please install AWS CLI first." -ForegroundColor Red
    exit 1
}

# Configuration
$LambdaPackageDir = "lambda_package"
$PythonVersion = "3.11"

Write-Host "📦 Creating Lambda deployment package..." -ForegroundColor Yellow

# Create Lambda package directory
if (Test-Path $LambdaPackageDir) {
    Remove-Item -Recurse -Force $LambdaPackageDir
}
New-Item -ItemType Directory -Path $LambdaPackageDir | Out-Null

# Copy Lambda function code
Copy-Item "aws_lambda_deployment.py" $LambdaPackageDir

# Create requirements.txt for Lambda (minimal dependencies)
$requirementsContent = @"
notion-client==2.3.0
openai==1.3.7
requests==2.31.0
beautifulsoup4==4.12.2
PyPDF2==3.0.1
httpx==0.27.2
pydantic==2.11.7
"@

$requirementsContent | Out-File -FilePath "$LambdaPackageDir\requirements.txt" -Encoding UTF8

# Install dependencies in the package directory
Write-Host "📥 Installing Python dependencies..." -ForegroundColor Yellow
Push-Location $LambdaPackageDir
try {
    python -m pip install -r requirements.txt -t . --platform manylinux2014_x86_64 --only-binary=:all:
} catch {
    Write-Host "⚠️  Platform-specific installation failed, trying standard install..." -ForegroundColor Yellow
    python -m pip install -r requirements.txt -t .
}
Pop-Location

# Remove unnecessary files to reduce package size
Write-Host "🧹 Cleaning up package..." -ForegroundColor Yellow
Push-Location $LambdaPackageDir
try {
    Get-ChildItem -Recurse -Directory -Name "__pycache__" | ForEach-Object { Remove-Item -Recurse -Force $_ }
    Get-ChildItem -Recurse -Directory -Name "*.dist-info" | ForEach-Object { Remove-Item -Recurse -Force $_ }
    Get-ChildItem -Recurse -Directory -Name "*.egg-info" | ForEach-Object { Remove-Item -Recurse -Force $_ }
    Get-ChildItem -Recurse -File -Name "*.pyc" | Remove-Item
} catch {
    Write-Host "⚠️  Some cleanup operations failed, continuing..." -ForegroundColor Yellow
}
Pop-Location

Write-Host "✅ Lambda package created successfully!" -ForegroundColor Green

# Check if terraform.tfvars exists
if (-not (Test-Path "terraform.tfvars")) {
    Write-Host "⚠️  terraform.tfvars not found. Creating template..." -ForegroundColor Yellow
    
    $tfvarsContent = @"
# AWS Configuration
aws_region = "$AwsRegion"

# Notion Configuration
notion_token = "your_notion_integration_token_here"
notion_database_id = "your_database_id_here"

# OpenAI Configuration
openai_api_key = "your_openai_api_key_here"
"@

    $tfvarsContent | Out-File -FilePath "terraform.tfvars" -Encoding UTF8
    
    Write-Host "📝 Please edit terraform.tfvars with your actual values before continuing." -ForegroundColor Yellow
    Write-Host "   Then run this script again." -ForegroundColor Yellow
    exit 1
}

# Initialize Terraform
Write-Host "🔧 Initializing Terraform..." -ForegroundColor Yellow
terraform init

# Plan deployment
Write-Host "📋 Planning Terraform deployment..." -ForegroundColor Yellow
terraform plan -out=tfplan

# Confirm deployment
Write-Host ""
Write-Host "⚠️  This will create AWS resources that may incur costs." -ForegroundColor Red
$confirmation = Read-Host "Do you want to proceed with the deployment? (y/N)"
if ($confirmation -ne "y" -and $confirmation -ne "Y") {
    Write-Host "❌ Deployment cancelled." -ForegroundColor Yellow
    exit 1
}

# Apply deployment
Write-Host "🚀 Deploying to AWS..." -ForegroundColor Green
terraform apply tfplan

# Clean up
Remove-Item -Force tfplan -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "🎉 Deployment completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Resources created:" -ForegroundColor Cyan
Write-Host "   - Lambda function: $(terraform output -raw lambda_function_name)" -ForegroundColor White
Write-Host "   - CloudWatch logs: $(terraform output -raw cloudwatch_log_group)" -ForegroundColor White
Write-Host "   - EventBridge rule: $(terraform output -raw eventbridge_rule_arn)" -ForegroundColor White
Write-Host ""
Write-Host "🔍 Monitor your function:" -ForegroundColor Cyan
Write-Host "   - Logs: https://console.aws.amazon.com/cloudwatch/home#logsV2:log-groups/$(terraform output -raw cloudwatch_log_group)" -ForegroundColor White
Write-Host "   - Lambda: https://console.aws.amazon.com/lambda/home#/functions/$(terraform output -raw lambda_function_name)" -ForegroundColor White
Write-Host ""
Write-Host "⏰ Your summarizer will now run automatically every 4 hours!" -ForegroundColor Green
Write-Host "💡 To test manually, you can invoke the Lambda function from the AWS Console." -ForegroundColor Yellow


