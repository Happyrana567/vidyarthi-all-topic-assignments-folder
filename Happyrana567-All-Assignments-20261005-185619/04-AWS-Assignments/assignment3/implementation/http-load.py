import urllib.request, time, sys, json, concurrent.futures
mode=sys.argv[1];duration=int(sys.argv[2]);started=time.monotonic();end=started+duration
import signal
def stop(signum, frame):
 global end
 end=0
signal.signal(signal.SIGTERM, stop)
base='http://happy-a23-nginx-457724639.us-east-1.elb.amazonaws.com'
def worker():
 counts={};total=0
 while time.monotonic()<end:
  try:
   req=urllib.request.Request(base+('/load.bin' if mode=='out' else '/health.txt'),data=(b'x'*262144 if mode=='in' else None))
   with urllib.request.urlopen(req,timeout=8) as r:r.read();code=str(r.status)
  except urllib.error.HTTPError as e:code=str(e.code);e.read()
  except Exception as e:code=type(e).__name__
  counts[code]=counts.get(code,0)+1;total+=1
  time.sleep(0.15 if mode=='requests' else 0.3)
 return counts
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as ex:result=list(ex.map(lambda _:worker(),range(2)))
print(json.dumps({'mode':mode,'configured_max_duration_seconds':duration,'actual_duration_seconds':round(time.monotonic()-started,2),'workers':result},indent=2))
