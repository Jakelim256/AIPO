#!/usr/bin/env python3
"""
Lightweight HTTP-based Elasticsearch client for clair-es-query agent
No dependencies except requests - direct ES API access
"""

import json
import os
from typing import Dict, Any, Optional, Union, List
import requests
from urllib.parse import urljoin
import urllib3
from pathlib import Path

# Suppress SSL warnings when verify_ssl=False
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)


def load_env_file(env_path: str = None):
    """
    Load environment variables from .env file

    Args:
        env_path: Path to .env file (default: .env in script directory)
    """
    if env_path is None:
        script_dir = Path(__file__).parent
        env_path = script_dir / '.env'

    env_file = Path(env_path)
    if not env_file.exists():
        return

    with open(env_file, 'r') as f:
        for line in f:
            line = line.strip()
            # Skip empty lines and comments
            if not line or line.startswith('#'):
                continue

            # Parse KEY=VALUE
            if '=' in line:
                key, value = line.split('=', 1)
                key = key.strip()
                value = value.strip().strip('"').strip("'")

                # Only set if not already in environment
                if key not in os.environ:
                    os.environ[key] = value


# Auto-load .env file if exists
load_env_file()


class ESHttpClient:
    """Lightweight Elasticsearch HTTP client"""
    
    def __init__(self,
                 base_url: str = None,
                 username: str = None,
                 password: str = None,
                 timeout: int = 30,
                 verify_ssl: bool = False):
        """
        Initialize ES HTTP client

        Args:
            base_url: Elasticsearch URL (default: http://localhost:9200)
            username: Basic auth username
            password: Basic auth password
            timeout: Request timeout in seconds
            verify_ssl: Verify SSL certificates
        """
        self.base_url = base_url or os.getenv("ES_URL", "http://localhost:9200")
        self.timeout = timeout
        self.verify_ssl = verify_ssl
        self.session = requests.Session()

        # Setup authentication
        if username and password:
            self.session.auth = (username, password)
        elif os.getenv("ES_USER") and os.getenv("ES_PASS"):
            self.session.auth = (os.getenv("ES_USER"), os.getenv("ES_PASS"))

        # Common headers
        self.session.headers.update({
            "Content-Type": "application/json",
            "Accept": "application/json"
        })

        # Configure adapter for connection pooling with HTTPS support
        from requests.adapters import HTTPAdapter
        adapter = HTTPAdapter(
            pool_connections=10,
            pool_maxsize=10,
            max_retries=3
        )
        self.session.mount('http://', adapter)
        self.session.mount('https://', adapter)
    
    def request(self, 
                method: str, 
                path: str, 
                body: Optional[Dict] = None,
                params: Optional[Dict] = None) -> Union[Dict, List, str]:
        """
        Execute HTTP request to Elasticsearch
        
        Args:
            method: HTTP method (GET, POST, PUT, DELETE, HEAD)
            path: API path (e.g., /_search, /index/_doc/1)
            body: Request body (for POST/PUT)
            params: Query parameters
            
        Returns:
            Response data (parsed JSON or text)
            
        Raises:
            requests.exceptions.RequestException: On request failure
        """
        url = urljoin(self.base_url, path)
        
        kwargs = {
            "timeout": self.timeout,
            "verify": self.verify_ssl,
            "params": params
        }
        
        if body is not None:
            kwargs["json"] = body
        
        response = self.session.request(method, url, **kwargs)
        response.raise_for_status()
        
        # Parse response
        content_type = response.headers.get("Content-Type", "")
        if "application/json" in content_type:
            return response.json()
        else:
            return response.text
    
    # ==================== Convenience Methods ====================
    
    def search(self, index: str = None, query: Dict = None, **params) -> Dict:
        """
        Search documents
        
        Args:
            index: Index name or pattern (optional)
            query: Query DSL body
            **params: Additional parameters (size, from, timeout, etc.)
            
        Returns:
            Search results
        """
        path = f"/{index}/_search" if index else "/_search"
        return self.request("POST", path, body=query, params=params)
    
    def get(self, index: str, id: str, **params) -> Dict:
        """Get document by ID"""
        return self.request("GET", f"/{index}/_doc/{id}", params=params)
    
    def index(self, index: str, doc: Dict, id: str = None, **params) -> Dict:
        """Index a document"""
        if id:
            return self.request("PUT", f"/{index}/_doc/{id}", body=doc, params=params)
        else:
            return self.request("POST", f"/{index}/_doc", body=doc, params=params)
    
    def delete(self, index: str, id: str, **params) -> Dict:
        """Delete document by ID"""
        return self.request("DELETE", f"/{index}/_doc/{id}", params=params)
    
    def bulk(self, operations: Union[List[Dict], str], **params) -> Dict:
        """
        Bulk operations
        
        Args:
            operations: List of operations or NDJSON string
            **params: Additional parameters
        """
        if isinstance(operations, list):
            # Convert to NDJSON
            body = "\n".join(json.dumps(op) for op in operations) + "\n"
        else:
            body = operations
        
        # Bulk API requires special content type
        headers = {"Content-Type": "application/x-ndjson"}
        response = self.session.post(
            urljoin(self.base_url, "/_bulk"),
            data=body,
            headers=headers,
            params=params,
            timeout=self.timeout,
            verify=self.verify_ssl
        )
        response.raise_for_status()
        return response.json()
    
    def count(self, index: str = None, query: Dict = None, **params) -> int:
        """Count documents"""
        path = f"/{index}/_count" if index else "/_count"
        body = {"query": query} if query else None
        result = self.request("POST", path, body=body, params=params)
        return result["count"]
    
    
    def cat(self, api: str, **params) -> Union[List[Dict], str]:
        """
        CAT APIs (compact and aligned text)
        
        Args:
            api: CAT API name (indices, aliases, health, etc.)
            **params: Parameters (format=json for JSON output)
            
        Returns:
            Response data
        """
        return self.request("GET", f"/_cat/{api}", params=params)
    
    def indices(self, pattern: str = None, **params) -> List[Dict]:
        """List indices"""
        params["format"] = "json"
        if pattern:
            params["index"] = pattern
        return self.cat("indices", **params)
    
    def aliases(self, **params) -> List[Dict]:
        """List aliases"""
        params["format"] = "json"
        return self.cat("aliases", **params)
    
    def health(self, **params) -> Dict:
        """Cluster health"""
        return self.request("GET", "/_cluster/health", params=params)
    
    def mapping(self, index: str) -> Dict:
        """Get index mapping"""
        return self.request("GET", f"/{index}/_mapping")
    
    def settings(self, index: str) -> Dict:
        """Get index settings"""
        return self.request("GET", f"/{index}/_settings")
    
    def refresh(self, index: str = None) -> Dict:
        """Refresh indices"""
        path = f"/{index}/_refresh" if index else "/_refresh"
        return self.request("POST", path)
    
    def analyze(self, text: str, analyzer: str = None, index: str = None) -> Dict:
        """Analyze text"""
        body = {"text": text}
        if analyzer:
            body["analyzer"] = analyzer
        
        path = f"/{index}/_analyze" if index else "/_analyze"
        return self.request("POST", path, body=body)


# ==================== CLI for Testing ====================

def main():
    """Simple CLI for testing"""
    import argparse
    
    parser = argparse.ArgumentParser(description="ES HTTP Client")
    parser.add_argument("--url", default="http://localhost:9200", help="Elasticsearch URL")
    parser.add_argument("--user", help="Username")
    parser.add_argument("--pass", dest="password", help="Password")
    
    subparsers = parser.add_subparsers(dest="command", help="Commands")
    
    # Search
    search_parser = subparsers.add_parser("search", help="Search documents")
    search_parser.add_argument("index", nargs="?", help="Index pattern")
    search_parser.add_argument("-q", "--query", help="Query DSL (JSON)")
    search_parser.add_argument("-s", "--size", type=int, default=10)
    
    
    # Indices
    indices_parser = subparsers.add_parser("indices", help="List indices")
    indices_parser.add_argument("pattern", nargs="?", default="*")
    
    # Count
    count_parser = subparsers.add_parser("count", help="Count documents")
    count_parser.add_argument("index", help="Index pattern")
    count_parser.add_argument("-q", "--query", help="Query DSL (JSON)")
    
    args = parser.parse_args()

    # Create client (environment variables take precedence)
    client = ESHttpClient(
        base_url=os.getenv("ES_URL") or args.url,
        username=os.getenv("ES_USER") or args.user,
        password=os.getenv("ES_PASS") or args.password
    )
    
    try:
        if args.command == "search":
            query = json.loads(args.query) if args.query else {"query": {"match_all": {}}}
            query["size"] = args.size
            result = client.search(index=args.index, query=query)
            print(json.dumps(result, indent=2, ensure_ascii=False))
        
        elif args.command == "indices":
            indices = client.indices(args.pattern)
            for idx in indices:
                print(f"{idx['index']:50} {idx.get('docs.count', 'N/A'):>10} docs")
        
        elif args.command == "count":
            query = json.loads(args.query) if args.query else None
            count = client.count(index=args.index, query=query)
            print(f"Count: {count}")
        
        else:
            parser.print_help()
    
    except requests.exceptions.RequestException as e:
        print(f"Error: {e}")
        if hasattr(e, "response") and e.response is not None:
            try:
                error_body = e.response.json()
                print(json.dumps(error_body, indent=2))
            except:
                print(e.response.text)


if __name__ == "__main__":
    main()