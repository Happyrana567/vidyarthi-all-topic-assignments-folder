#!/usr/bin/env python3
import subprocess
import urllib.request
import json
import time
from pathlib import Path
root = Path(__file__).resolve().parent.parent

def docker(*args):
    return subprocess.check_output(['docker', *args], cwd=root, text=True).strip()

stopped = []
try:
    for service in ['attendance', 'employee', 'salary']:
        ids = docker('compose', 'ps', '-q', service).splitlines()
        assert len(ids) >= 2, f'{service}: requires at least two replicas'
        stopped.append(ids[0])
        print('Stopping one replica:', docker('inspect', '--format', '{{.Name}}', ids[0]), flush=True)
        docker('stop', ids[0])
    for i in range(5):
        for path in ['/attendance/healthz', '/employee/search/all', '/salary/search/all']:
            with urllib.request.urlopen('http://127.0.0.1:8300' + path, timeout=15) as r:
                body = json.load(r)
                assert r.status == 200
                assert isinstance(body, list) if 'search' in path else body['mysql'] == 'up'
                print(f'Round {i+1}: {path} HTTP 200 with one replica stopped', flush=True)
    print('PASS: all three APIs available with one replica each stopped.', flush=True)
finally:
    for cid in stopped:
        docker('start', cid)
        print('Restarted:', docker('inspect', '--format', '{{.Name}}', cid), flush=True)
