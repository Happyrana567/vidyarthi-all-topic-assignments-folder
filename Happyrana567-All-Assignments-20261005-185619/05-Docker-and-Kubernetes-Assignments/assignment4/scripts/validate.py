#!/usr/bin/env python3
"""Validate real API writes, reads, dependencies and frontend routing."""
import json
import sys
import time
import urllib.request
base = sys.argv[1] if len(sys.argv) > 1 else 'http://127.0.0.1:8300'
record_id = int(time.time()) % 1000000

def request(path, data=None):
    payload = json.dumps(data).encode() if data is not None else None
    req = urllib.request.Request(base + path, data=payload, headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=30) as response:
        body = response.read().decode()
        print(f'{req.get_method()} {path}: HTTP {response.status}')
        return json.loads(body) if body else None

employee = {'id': str(record_id), 'name': 'Happy Demo', 'job_role': 'DevOps Engineer', 'joining_date': '2026-10-14', 'address': 'Demo address', 'location': 'India', 'status': 'Active', 'email': 'happy@example.com', 'annual_package': 600000, 'phone_number': '0000000000'}
request('/employee/create', employee)
request('/attendance/create', {'id': record_id, 'status': 'Present', 'date': '2026-10-14'})
for attempt in range(20):
    employees = request('/employee/search/all')
    salaries = request('/salary/search/all')
    if any(str(e['id']) == str(record_id) for e in employees or []) and any(str(s['id']) == str(record_id) for s in salaries or []):
        break
    time.sleep(2)
else:
    raise AssertionError('Employee/Salary record not visible through Elasticsearch')
attendance = request('/attendance/search')
assert isinstance(attendance, list) and any(str(a['id']) == str(record_id) for a in attendance), 'Attendance insert was not persisted'
assert request('/attendance/healthz')['mysql'] == 'up'
request('/employee/healthz')
for path in ['/', '/employee-list', '/attendance-list', '/salary-list']:
    with urllib.request.urlopen(base + path, timeout=15) as response:
        assert response.status == 200 and '<html' in response.read().decode().lower()
        print(f'GET {path}: HTTP 200 (frontend HTML)')
print(f'PASS: Employee {record_id} stored/read; Salary reads same ES record; Attendance stored/read from MySQL.')
print('Employee:', json.dumps(next(e for e in employees if str(e['id']) == str(record_id))))
print('Salary:', json.dumps(next(s for s in salaries if str(s['id']) == str(record_id))))
print('Attendance:', json.dumps(next(a for a in attendance if str(a['id']) == str(record_id))))
