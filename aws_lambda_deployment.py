#!/usr/bin/env python3
"""
AWS Lambda function for Notion Article Summarizer.
This version is optimized for serverless execution and can be triggered every 4 hours via EventBridge.
"""

import json
import os
import logging
import requests
from bs4 import BeautifulSoup
from notion_client import Client
from openai import OpenAI
import io
import PyPDF2
from urllib.parse import urlparse

# Configure logging for Lambda
logger = logging.getLogger()
logger.setLevel(logging.INFO)

class NotionArticleSummarizer:
    def __init__(self):
        """Initialize the NotionArticleSummarizer with API clients."""
        # Initialize Notion client
        self.notion = Client(auth=os.environ['NOTION_TOKEN'])
        
        # Initialize OpenAI client
        self.openai = OpenAI(api_key=os.environ['OPENAI_API_KEY'])
        
        # Notion database ID
        self.database_id = os.environ['NOTION_DATABASE_ID']
        
        if not all([os.environ.get('NOTION_TOKEN'), os.environ.get('OPENAI_API_KEY'), self.database_id]):
            raise ValueError("Missing required environment variables.")
    
    def get_database_entries(self):
        """Retrieve all entries from the Notion database."""
        try:
            response = self.notion.databases.query(
                database_id=self.database_id
            )
            return response.get('results', [])
        except Exception as e:
            logger.error(f"Error retrieving database entries: {e}")
            return []
    
    def extract_article_content(self, url):
        """Extract article content from a given URL, handling both HTML and PDF files."""
        try:
            headers = {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
            }
            
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            
            # Check if it's a PDF file
            if self._is_pdf_url(url) or self._is_pdf_content(response):
                logger.info(f"Processing PDF file: {url}")
                return self._extract_pdf_content(response.content)
            else:
                logger.info(f"Processing HTML content: {url}")
                return self._extract_html_content(response.content)
                
        except Exception as e:
            logger.error(f"Error extracting content from {url}: {e}")
            return None
    
    def _is_pdf_url(self, url):
        """Check if URL points to a PDF file."""
        parsed_url = urlparse(url)
        path = parsed_url.path.lower()
        return path.endswith('.pdf') or 'pdf' in path
    
    def _is_pdf_content(self, response):
        """Check if response content is a PDF based on headers and content."""
        content_type = response.headers.get('content-type', '').lower()
        return ('pdf' in content_type or 
                response.content.startswith(b'%PDF') or
                'application/pdf' in content_type)
    
    def _extract_pdf_content(self, pdf_content):
        """Extract text content from PDF bytes."""
        try:
            pdf_file = io.BytesIO(pdf_content)
            pdf_reader = PyPDF2.PdfReader(pdf_file)
            
            if not pdf_reader.pages:
                return None
            
            text_content = []
            for page in pdf_reader.pages:
                try:
                    page_text = page.extract_text()
                    if page_text.strip():
                        text_content.append(page_text.strip())
                except Exception as e:
                    logger.warning(f"Error extracting text from page: {e}")
                    continue
            
            if not text_content:
                return None
            
            full_text = ' '.join(text_content)
            cleaned_text = ' '.join(full_text.split())
            
            if len(cleaned_text) > 100:
                return cleaned_text[:8000]
            else:
                return None
                
        except Exception as e:
            logger.error(f"Error processing PDF content: {e}")
            return None
    
    def _extract_html_content(self, html_content):
        """Extract text content from HTML."""
        try:
            soup = BeautifulSoup(html_content, 'html.parser')
            
            # Remove script and style elements
            for script in soup(["script", "style", "nav", "header", "footer", "aside"]):
                script.decompose()
            
            # Try to find the main content area
            content_selectors = [
                'article', '[role="main"]', '.content', '.post-content',
                '.article-content', 'main', '.entry-content'
            ]
            
            content = None
            for selector in content_selectors:
                content = soup.select_one(selector)
                if content:
                    break
            
            if not content:
                content = soup.find('body')
            
            if content:
                paragraphs = content.find_all(['p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6'])
                text = ' '.join([p.get_text().strip() for p in paragraphs if p.get_text().strip()])
                text = ' '.join(text.split())
                
                if len(text) > 100:
                    return text[:5000]
                else:
                    return None
            else:
                return None
                
        except Exception as e:
            logger.error(f"Error extracting HTML content: {e}")
            return None
    
    def generate_summary(self, article_content):
        """Generate a 150-word summary using OpenAI."""
        try:
            prompt = f"""Please provide a concise 150-word summary of the following article. Focus on the main points and key insights:

{article_content}

Summary:"""
            
            response = self.openai.chat.completions.create(
                model="gpt-3.5-turbo",
                messages=[
                    {"role": "system", "content": "You are a helpful assistant that creates concise, informative summaries of articles."},
                    {"role": "user", "content": prompt}
                ],
                max_tokens=200,
                temperature=0.3
            )
            
            summary = response.choices[0].message.content.strip()
            
            # Ensure summary is approximately 150 words
            word_count = len(summary.split())
            if word_count > 200:
                words = summary.split()[:150]
                summary = ' '.join(words) + "..."
            
            return summary
            
        except Exception as e:
            logger.error(f"Error generating summary: {e}")
            return "Error: Could not generate summary"
    
    def update_notion_row(self, page_id, summary):
        """Update a Notion page with the generated summary."""
        try:
            self.notion.pages.update(
                page_id=page_id,
                properties={
                    "Summary": {
                        "rich_text": [
                            {
                                "text": {
                                    "content": summary
                                }
                            }
                        ]
                    }
                }
            )
            logger.info(f"Successfully updated page {page_id} with summary")
            return True
        except Exception as e:
            logger.error(f"Error updating Notion page {page_id}: {e}")
            return False
    
    def process_database(self):
        """Main method to process all entries in the database."""
        logger.info("Starting database processing...")
        
        entries = self.get_database_entries()
        if not entries:
            logger.warning("No entries found in database")
            return {"processed": 0, "errors": 0, "message": "No entries found"}
        
        logger.info(f"Found {len(entries)} entries to process")
        
        processed_count = 0
        error_count = 0
        
        for entry in entries:
            try:
                # Get the Link property
                link_property = entry.get('properties', {}).get('Link', {})
                
                if not link_property or not link_property.get('url'):
                    logger.info(f"Skipping entry {entry['id']} - no link found")
                    continue
                
                url = link_property['url']
                logger.info(f"Processing URL: {url}")
                
                # Check if Summary already exists
                summary_property = entry.get('properties', {}).get('Summary', {})
                if summary_property and summary_property.get('rich_text'):
                    logger.info(f"Skipping entry {entry['id']} - summary already exists")
                    continue
                
                # Extract article content
                article_content = self.extract_article_content(url)
                if not article_content:
                    logger.warning(f"Could not extract content from {url}")
                    continue
                
                # Generate summary
                summary = self.generate_summary(article_content)
                
                # Update Notion
                if self.update_notion_row(entry['id'], summary):
                    processed_count += 1
                    logger.info(f"Successfully processed entry {entry['id']}")
                else:
                    error_count += 1
                
            except Exception as e:
                logger.error(f"Error processing entry {entry.get('id', 'unknown')}: {e}")
                error_count += 1
                continue
        
        result = {
            "processed": processed_count,
            "errors": error_count,
            "total_entries": len(entries),
            "message": f"Processing complete. Processed: {processed_count}, Errors: {error_count}"
        }
        
        logger.info(result["message"])
        return result

def lambda_handler(event, context):
    """AWS Lambda handler function."""
    try:
        logger.info("Starting Notion Article Summarizer Lambda function")
        
        # Initialize the summarizer
        summarizer = NotionArticleSummarizer()
        
        # Process the database
        result = summarizer.process_database()
        
        return {
            'statusCode': 200,
            'body': json.dumps(result),
            'headers': {
                'Content-Type': 'application/json'
            }
        }
        
    except Exception as e:
        logger.error(f"Lambda function error: {e}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e),
                'message': 'Internal server error'
            }),
            'headers': {
                'Content-Type': 'application/json'
            }
        }


