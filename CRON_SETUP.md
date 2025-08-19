# 🕐 Automated Scheduling Setup Guide

This guide shows you how to set up your Notion Article Summarizer to run automatically every 4 hours.

## 🖥️ **Option 1: Windows Task Scheduler (Recommended)**

### **Virtual Environment Setup**

Before setting up the scheduler, ensure your virtual environment is properly configured:

1. **Activate your virtual environment**:
   ```bash
   .venv\Scripts\activate
   ```

2. **Install dependencies in the virtual environment**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Verify the virtual environment works**:
   ```bash
   python notion_summarizer.py
   ```

### **Quick Setup (PowerShell - Run as Administrator)**

1. **Install the schedule library**:
   ```bash
   pip install schedule==1.2.0
   ```

2. **Run the setup script**:
   ```powershell
   # Right-click PowerShell and select "Run as Administrator"
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   .\setup_task_scheduler.ps1
   ```

### **Manual Setup (GUI)**

1. **Open Task Scheduler**:
   - Press `Win + R`, type `taskschd.msc`, press Enter

2. **Create Basic Task**:
   - Click "Create Basic Task"
   - Name: `Notion Article Summarizer`
   - Description: `Runs every 4 hours to summarize articles`

3. **Set Trigger**:
   - Choose "Daily"
   - Set start time (e.g., 12:00 AM)
   - Click "Next"

4. **Set Recurrence**:
   - Check "Repeat task every"
   - Set to `4 hours`
   - Set duration to `24 hours`
   - Click "Next"

5. **Set Action**:
   - Choose "Start a program"
   - Program: `C:\Users\mano.kalathil\notion-summarizer\.venv\Scripts\python.exe`
   - Arguments: `"C:\Users\mano.kalathil\notion-summarizer\notion_summarizer.py"`
   - Start in: `C:\Users\mano.kalathil\notion-summarizer`
   - Click "Next"

6. **Finish**:
   - Review settings and click "Finish"

## 🐍 **Option 2: Python Scheduler (Continuous Running)**

### **Setup**

1. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

2. **Run the scheduler**:
   ```bash
   python scheduler.py
   ```

3. **Keep it running**:
   - The scheduler will run continuously
   - It will execute the summarizer every 4 hours
   - Press `Ctrl+C` to stop

### **Run as Windows Service**

1. **Install NSSM** (Non-Sucking Service Manager):
   - Download from: https://nssm.cc/
   - Extract to a folder in your PATH

2. **Create the service**:
   ```cmd
   nssm install "NotionSummarizer" "C:\Users\mano.kalathil\notion-summarizer\.venv\Scripts\python.exe"
   nssm set "NotionSummarizer" AppParameters "C:\Users\mano.kalathil\notion-summarizer\scheduler.py"
   nssm set "NotionSummarizer" AppDirectory "C:\Users\mano.kalathil\notion-summarizer"
   nssm set "NotionSummarizer" AppStdout "C:\Users\mano.kalathil\notion-summarizer\service.log"
   nssm set "NotionSummarizer" AppStderr "C:\Users\mano.kalathil\notion-summarizer\service.log"
   ```

3. **Start the service**:
   ```cmd
   nssm start "NotionSummarizer"
   ```

## 🐧 **Option 3: WSL Cron (Linux Subsystem)**

If you have Windows Subsystem for Linux installed:

1. **Open WSL terminal**

2. **Edit crontab**:
   ```bash
   crontab -e
   ```

3. **Add this line**:
   ```cron
   0 */4 * * * cd /mnt/c/Users/mano.kalathil/notion-summarizer && .venv/Scripts/python.exe notion_summarizer.py >> /mnt/c/Users/mano.kalathil/notion-summarizer/cron.log 2>&1
   ```

4. **Save and exit** (Ctrl+X, Y, Enter)

## 📋 **Schedule Options**

### **Every 4 Hours (Default)**
- Runs at: 00:00, 04:00, 08:00, 12:00, 16:00, 20:00
- Good for keeping summaries up-to-date

### **Custom Times**
- **Business hours**: 09:00, 13:00, 17:00
- **Morning/Evening**: 08:00, 12:00, 16:00, 20:00
- **Night shift**: 02:00, 06:00, 10:00, 14:00, 18:00, 22:00

### **Modify the Schedule**
Edit `scheduler.py` and change this line:
```python
# Every 4 hours
schedule.every(4).hours.do(run_summarizer)

# Every 6 hours
schedule.every(6).hours.do(run_summarizer)

# Every 8 hours
schedule.every(8).hours.do(run_summarizer)
```

## 🔧 **Troubleshooting**

### **Task Scheduler Issues**
- **"Task not running"**: Check if Python is in PATH
- **"Access denied"**: Run PowerShell as Administrator
- **"Script not found"**: Verify the file path is correct

### **Python Scheduler Issues**
- **"Module not found"**: Run `pip install -r requirements.txt`
- **"Permission denied"**: Check file permissions
- **"Service won't start"**: Check NSSM configuration

### **Common Solutions**
1. **Test manually first**: Run `python notion_summarizer.py` to ensure it works
2. **Check logs**: Look at `scheduler.log` for error messages
3. **Verify environment**: Ensure `.env` file is properly configured
4. **Check Python path**: Verify Python is accessible from command line

## 📊 **Monitoring**

### **Log Files**
- **scheduler.log**: Python scheduler activity
- **cron.log**: WSL cron output (if using cron)
- **service.log**: Windows service output (if using NSSM)

### **Task Scheduler Monitoring**
1. Open Task Scheduler
2. Find your task
3. Check "Last Run Result" and "Next Run Time"
4. View "History" tab for detailed logs

### **Health Checks**
- Check if summaries are being added to Notion
- Monitor API usage (OpenAI, Notion)
- Verify network connectivity

## 🚀 **Best Practices**

1. **Start with manual testing**: Ensure the script works before automating
2. **Use Windows Task Scheduler**: Most reliable on Windows
3. **Monitor logs**: Check for errors and performance issues
4. **Set reasonable timeouts**: 5 minutes should be sufficient
5. **Test during off-peak hours**: Avoid running during high-traffic periods
6. **Backup your database**: Before running automated scripts
7. **Monitor API limits**: Don't exceed OpenAI or Notion rate limits

## 📝 **Quick Start Commands**

```bash
# Activate virtual environment
.venv\Scripts\activate

# Install dependencies in virtual environment
pip install -r requirements.txt

# Test the script manually
python notion_summarizer.py

# Set up Windows Task Scheduler (as Administrator)
.\setup_task_scheduler.ps1

# Or run Python scheduler manually
python scheduler.py
```

## 🔧 **Virtual Environment Notes**

- **Windows**: Virtual environment Python is located at `.venv\Scripts\python.exe`
- **WSL/Linux**: Virtual environment Python is located at `.venv/bin/python`
- **All schedulers now automatically use your virtual environment**
- **Ensure your `.env` file is in the project root directory**

Your Notion Article Summarizer will now run automatically every 4 hours! 🎉
