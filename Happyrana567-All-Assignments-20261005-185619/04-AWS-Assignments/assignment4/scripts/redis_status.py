#!/usr/bin/env python3
"""Read-only HTTP status for ALB; Redis credentials never enter responses."""
import json
import os
import socket
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

def redis_ready():
    password = next(line.split(None, 1)[1].strip() for line in Path('/etc/redis/redis.conf').read_text().splitlines() if line.startswith('requirepass '))
    env = dict(os.environ, REDISCLI_AUTH=password)
    result = subprocess.run(['redis-cli', '-h', '127.0.0.1', 'PING'], env=env, text=True, capture_output=True, timeout=3)
    return result.returncode == 0 and result.stdout.strip() == 'PONG'

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path not in ['/', '/health']:
            self.send_error(404)
            return
        try:
            healthy = redis_ready()
        except (OSError, StopIteration, subprocess.TimeoutExpired):
            healthy = False
        status = 200 if healthy else 503
        data = {'service': 'Redis', 'status': 'healthy' if healthy else 'unavailable', 'node': socket.gethostname(), 'replication': 'standalone'}
        if self.path == '/health':
            body = json.dumps(data).encode()
            mime = 'application/json'
        else:
            # Hostname is an AWS-assigned Linux hostname; no user input is rendered.
            body = ("<!doctype html><html><head><title>Redis Status</title></head><body>"
                    "<h1>Redis Status</h1><p>Status: " + data['status'] + "</p><p>Node: " + data['node'] +
                    "</p><p>Standalone assignment instance</p></body></html>").encode()
            mime = 'text/html; charset=utf-8'
        self.send_response(status)
        self.send_header('Content-Type', mime)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

if __name__ == '__main__':
    ThreadingHTTPServer(('0.0.0.0', 8080), Handler).serve_forever()
