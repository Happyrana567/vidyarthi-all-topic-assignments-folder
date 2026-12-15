#!/usr/bin/env bash
set -euo pipefail
minikube kubectl -- get pods -n ot-assignment5-option2
minikube kubectl -- exec -i -n ot-assignment5-option2 attendance-mysql -c attendance-mysql -- python - <<'PY'
import json, time, urllib.request
from pathlib import Path
print('Attendance configuration:')
print(Path('/app/config/config.yaml').read_text())
base='http://127.0.0.1:8081'
with urllib.request.urlopen(base+'/attendance/healthz') as r:
    health=json.load(r)
    assert health['mysql']=='up'
    print('Health:',health)
id=int(time.time())%1000000
req=urllib.request.Request(base+'/attendance/create',data=json.dumps({'id':id,'status':'Present','date':'2026-10-14'}).encode(),headers={'Content-Type':'application/json'})
with urllib.request.urlopen(req) as r:
    print('Create:',r.status,r.read().decode())
with urllib.request.urlopen(base+'/attendance/search') as r:
    rows=json.load(r)
    assert any(row['id']==id for row in rows)
    print('Saved record:',next(row for row in rows if row['id']==id))
print('PASS: Attendance writes and reads through MySQL on localhost in the same pod.')
PY
