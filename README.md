# 📚 Notion Article Summarizer

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://www.python.org/downloads/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![AWS](https://img.shields.io/badge/AWS-Lambda-orange.svg)](https://aws.amazon.com/lambda/)
[![Notion](https://img.shields.io/badge/Notion-API-purple.svg)](https://developers.notion.com/)

> **NEW: Processes PDF files automatically** 🎉

An intelligent Python application that automatically summarizes articles from Notion database links using OpenAI's GPT-3.5-turbo. Supports both HTML and PDF content extraction with automated scheduling options.

## ✨ **Features**

- 🔗 **Notion Integration**: Seamlessly connects to your Notion database
- 🤖 **AI-Powered Summaries**: Generates concise 150-word summaries using OpenAI
- 📄 **Multi-Format Support**: Handles both HTML articles and PDF documents
- ⏰ **Automated Scheduling**: Runs every 4 hours via multiple scheduling options
- ☁️ **Cloud Deployment**: Ready for AWS Lambda deployment
- 🔒 **Secure**: Environment variable management for API keys
- 📊 **Comprehensive Logging**: Detailed execution tracking and error reporting

## 🏗️ **Architecture**

```
Notion Database (Link Column)
           ↓
    Article Content Extraction
           ↓
    OpenAI GPT-3.5-turbo
           ↓
    Summary Generation
           ↓
    Notion Database Update (Summary Column)
```

## 📋 **Prerequisites**

- **Python 3.11+**
- **Notion Integration Token** ([Get one here](https://www.notion.so/my-integrations))
- **OpenAI API Key** ([Get one here](https://platform.openai.com/api-keys))
- **Notion Database ID** (from your database URL)
- **PDF Support**: PyPDF2 and pypdf libraries

## 🚀 **Quick Start**

### **1. Clone the Repository**
```bash
git clone https://github.com/YOUR_USERNAME/notion-summarizer.git
cd notion-summarizer
```

### **2. Set Up Virtual Environment**
```bash
# Windows
python -m venv .venv
.venv\Scripts\activate

# Linux/Mac
python3 -m venv .venv
source .venv/bin/activate
```

### **3. Install Dependencies**
```bash
pip install -r requirements.txt
```

### **4. Configure Environment Variables**
```bash
# Copy the example file
cp env_example.txt .env

# Edit .env with your actual values
notion_token=your_notion_integration_token_here
notion_database_id=your_database_id_here
openai_api_key=your_openai_api_key_here
```

### **5. Test the Setup**
```bash
python notion_summarizer.py
```

## 🗄️ **Database Structure**

Your Notion database should have these columns:

| Column Name | Type | Description |
|-------------|------|-------------|
| **Link** | URL | Article URL (supports HTML and PDF) |
| **Summary** | Text | Generated summary (auto-populated) |
| *Other columns* | *Any* | Additional metadata as needed |

## 🔧 **Configuration Options**

### **Environment Variables**
```bash
# Notion API Configuration
NOTION_TOKEN=your_notion_integration_token_here
NOTION_DATABASE_ID=your_database_id_here

# OpenAI API Configuration
OPENAI_API_KEY=your_openai_api_key_here
```

### **Content Limits**
- **HTML Articles**: 5000 characters for summarization
- **PDF Documents**: 8000 characters for summarization
- **Summary Output**: ~150 words

## ⏰ **Scheduling Options**

### **Option 1: AWS Lambda (Recommended)**
```bash
# Deploy to AWS (Windows)
.\deploy_to_aws.ps1

# Deploy to AWS (Linux/Mac)
./deploy_to_aws.sh
```

### **Option 2: Windows Task Scheduler**
```powershell
# Run as Administrator
.\setup_task_scheduler.ps1
```

### **Option 3: Python Scheduler**
```bash
python scheduler.py
```

### **Option 4: WSL Cron (Linux)**
```bash
# Add to crontab
crontab -e
# Add: 0 */4 * * * cd /mnt/c/Users/mano.kalathil/notion-summarizer && .venv/Scripts/python.exe notion_summarizer.py >> cron.log 2>&1
```

## 📁 **Project Structure**

```
notion-summarizer/
├── 📄 notion_summarizer.py          # Main application
├── ☁️ aws_lambda_deployment.py      # AWS Lambda version
├── 🏗️ aws_deployment.tf            # Terraform infrastructure
├── 🚀 deploy_to_aws.ps1            # Windows deployment script
├── 🚀 deploy_to_aws.sh             # Linux/Mac deployment script
├── ⏰ scheduler.py                  # Python-based scheduler
├── ⏰ setup_task_scheduler.ps1      # Windows Task Scheduler setup
├── ⏰ run_summarizer.bat            # Batch file for Task Scheduler
├── 📋 requirements.txt              # Python dependencies
├── 🔐 env_example.txt               # Environment variables template
├── 📚 README.md                     # This file
├── 📚 AWS_DEPLOYMENT.md             # AWS deployment guide
├── 📚 CRON_SETUP.md                 # Scheduling setup guide
└── 📝 .gitignore                    # Git ignore rules
```

## 🔍 **Usage Examples**

### **Manual Execution**
```bash
# Run once
python notion_summarizer.py

# Run with verbose logging
python notion_summarizer.py --verbose
```

### **Scheduled Execution**
```bash
# Start Python scheduler (runs every 4 hours)
python scheduler.py

# Stop scheduler
Ctrl+C
```

## 🚨 **Troubleshooting**

### **Common Issues**

1. **Missing API Keys**: Ensure `.env` file is properly configured
2. **Notion Permission Errors**: Check integration permissions in Notion
3. **OpenAI Rate Limits**: Monitor API usage and adjust timing
4. **PDF Processing Errors**: Verify PyPDF2 and pypdf installation
5. **Virtual Environment**: Ensure `.venv` is activated

### **Debug Mode**
```bash
# Enable debug logging
export LOG_LEVEL=DEBUG
python notion_summarizer.py
```

## 🔐 **Security Considerations**

- **API Keys**: Never commit `.env` or `terraform.tfvars` files
- **Notion Integration**: Use minimal required permissions
- **OpenAI API**: Monitor usage and set rate limits
- **Network Access**: Consider VPC restrictions for AWS deployment

## 💰 **Cost Estimation**

### **Local Deployment**
- **OpenAI API**: ~$0.002 per article (GPT-3.5-turbo)
- **Notion API**: Free tier available
- **Infrastructure**: Your computer resources

### **AWS Deployment**
- **Lambda**: Free tier (1M requests/month)
- **EventBridge**: Free for basic rules
- **CloudWatch**: Free for first 5GB logs/month
- **Typical Monthly**: $0.50 - $2.00

## 🤝 **Contributing**

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Commit your changes**: `git commit -m 'Add amazing feature'`
4. **Push to the branch**: `git push origin feature/amazing-feature`
5. **Open a Pull Request**

## 📝 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 **Acknowledgments**

- [Notion API](https://developers.notion.com/) for database integration
- [OpenAI](https://openai.com/) for AI-powered summarization
- [AWS Lambda](https://aws.amazon.com/lambda/) for serverless deployment
- [BeautifulSoup](https://www.crummy.com/software/BeautifulSoup/) for HTML parsing
- [PyPDF2](https://pypdf2.readthedocs.io/) and [pypdf](https://pypdf.readthedocs.io/) for PDF processing

## 📞 **Support**

- **Issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/notion-summarizer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/YOUR_USERNAME/notion-summarizer/discussions)
- **Wiki**: [Project Wiki](https://github.com/YOUR_USERNAME/notion-summarizer/wiki)

---

**⭐ Star this repository if you find it helpful!**

**🔔 Don't forget to watch for updates and new features!**
