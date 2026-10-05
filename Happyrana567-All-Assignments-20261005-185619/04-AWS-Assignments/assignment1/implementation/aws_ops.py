import json,subprocess,datetime,pathlib
ROOT=pathlib.Path(__file__).resolve().parents[2]
STATE=pathlib.Path(__file__).parent/'resources.json'
s=json.loads(STATE.read_text()) if STATE.exists() else {}
def save(): STATE.write_text(json.dumps(s,indent=2))
def aws(service,operation,**kwargs):
 cmd=['aws',service,operation,'--region','us-east-1','--output','json','--no-cli-pager','--cli-connect-timeout','15','--cli-read-timeout','45']
 if kwargs: cmd+=['--cli-input-json',json.dumps(kwargs)]
 p=subprocess.run(cmd,capture_output=True,text=True)
 if p.returncode: raise RuntimeError(service+' '+operation+': '+p.stderr)
 return json.loads(p.stdout) if p.stdout.strip() else {}
def tags(name,assignment='shared'):
 return [{'Key':'Name','Value':name},{'Key':'Project','Value':'AWS35-Happyrana567-20260925'},{'Key':'Assignment','Value':assignment}]
def spec(kind,name,assignment='shared'):return [{'ResourceType':kind,'Tags':tags(name,assignment)}]
def keep(key,fn):
 if key not in s:s[key]=fn();save()
 print(key,s[key],flush=True)
 return s[key]
def evidence(n,name,data):
 p=ROOT/f'assignment{n}'/'evidence'/f'{name}.json'
 p.write_text(json.dumps({'captured_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'region':'us-east-1','data':data},indent=2))
