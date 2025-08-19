#!/usr/bin/env python3
"""
Python-based scheduler for Notion Article Summarizer.
This script runs the summarizer every 4 hours and can be run as a Windows service.
"""

import schedule
import time
import logging
import subprocess
import sys
import os
from datetime import datetime

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('scheduler.log'),
        logging.StreamHandler(sys.stdout)
    ]
)
logger = logging.getLogger(__name__)

def run_summarizer():
    """Run the Notion Article Summarizer script."""
    try:
        logger.info("Starting Notion Article Summarizer...")
        
        # Get the directory of this script
        script_dir = os.path.dirname(os.path.abspath(__file__))
        summarizer_script = os.path.join(script_dir, 'notion_summarizer.py')
        
        # Run the summarizer using virtual environment
        venv_python = os.path.join(script_dir, '.venv', 'Scripts', 'python.exe')
        if os.path.exists(venv_python):
            python_executable = venv_python
        else:
            python_executable = sys.executable
            logger.warning("Virtual environment not found, using system Python")
        
        result = subprocess.run(
            [python_executable, summarizer_script],
            capture_output=True,
            text=True,
            cwd=script_dir,
            timeout=300  # 5 minute timeout
        )
        
        if result.returncode == 0:
            logger.info("Summarizer completed successfully")
            if result.stdout:
                logger.info(f"Output: {result.stdout.strip()}")
        else:
            logger.error(f"Summarizer failed with return code {result.returncode}")
            if result.stderr:
                logger.error(f"Error: {result.stderr.strip()}")
                
    except subprocess.TimeoutExpired:
        logger.error("Summarizer timed out after 5 minutes")
    except Exception as e:
        logger.error(f"Error running summarizer: {e}")

def main():
    """Main scheduler function."""
    logger.info("Starting Notion Article Summarizer Scheduler...")
    
    # Schedule the job to run every 4 hours
    schedule.every(4).hours.do(run_summarizer)
    
    # Run immediately on startup
    logger.info("Running initial summarizer job...")
    run_summarizer()
    
    logger.info("Scheduler running. Press Ctrl+C to stop.")
    logger.info("Next run scheduled in 4 hours...")
    
    try:
        while True:
            schedule.run_pending()
            time.sleep(60)  # Check every minute
            
    except KeyboardInterrupt:
        logger.info("Scheduler stopped by user")
    except Exception as e:
        logger.error(f"Scheduler error: {e}")

if __name__ == "__main__":
    main()
