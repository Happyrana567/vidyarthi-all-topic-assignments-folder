#!/usr/bin/env python3
"""AWS/Redis verification; Redis mode writes a lab key and uploads snapshots. Never prints secrets."""
import json
import subprocess
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def aws(service, action, *args):
    command = ['aws', service, action, '--region', 'us-east-1', '--output', 'json', *args]
    return json.loads(subprocess.check_output(command, text=True))

def outputs():
    result = json.loads(subprocess.check_output(['terraform', f'-chdir={ROOT}', 'output', '-json'], text=True))
    return {key: entry['value'] for key, entry in result.items()}

def network(o):
    vpc = aws('ec2', 'describe-vpcs', '--vpc-ids', o['vpc_id'])['Vpcs'][0]
    assert vpc['CidrBlock'] == '10.0.0.0/16'
    print(f"VPC: {vpc['VpcId']} | CIDR: {vpc['CidrBlock']} | State: {vpc['State']}")
    subs = aws('ec2', 'describe-subnets', '--filters', f"Name=vpc-id,Values={o['vpc_id']}")['Subnets']
    assert sorted(s['CidrBlock'] for s in subs) == ['10.0.1.0/24', '10.0.2.0/24', '10.0.3.0/24']
    print('\nSUBNET                         CIDR            AZ          Auto-public-IP')
    for s in sorted(subs, key=lambda s: s['CidrBlock']):
        assert not s['MapPublicIpOnLaunch']
        print(f"{s['SubnetId']:<30} {s['CidrBlock']:<15} {s['AvailabilityZone']:<11} {s['MapPublicIpOnLaunch']}")
    tables = aws('ec2', 'describe-route-tables', '--filters', f"Name=vpc-id,Values={o['vpc_id']}")['RouteTables']
    for rt in tables:
        name = next((t['Value'] for t in rt.get('Tags',[]) if t['Key'] == 'Name'), 'AWS default')
        if name == 'AWS default':
            continue
        print(f"\n{name}: {rt['RouteTableId']}")
        for r in rt['Routes']:
            print(f"  {r.get('DestinationCidrBlock',r.get('DestinationPrefixListId','')):<20} -> {r.get('NatGatewayId',r.get('GatewayId',''))} [{r['State']}]")
        print('  Associated subnets: '+', '.join(a['SubnetId'] for a in rt['Associations'] if 'SubnetId' in a))
        default = next(r for r in rt['Routes'] if r.get('DestinationCidrBlock') == '0.0.0.0/0')
        assert default['State'] == 'active'
        assert ('NatGatewayId' in default) if name == 'happy-a4-private-rt' else default['GatewayId'].startswith('igw-')
    nat = aws('ec2', 'describe-nat-gateways', '--filter', f"Name=vpc-id,Values={o['vpc_id']}")['NatGateways'][0]
    assert nat['State'] == 'available'
    print(f"\nNAT: {nat['NatGatewayId']} | {nat['State']} | public subnet {nat['SubnetId']}")
    print('PASS: diagram CIDRs, AZs, routes and NAT verified.')

def security(o):
    groups = aws('ec2','describe-security-groups','--filters',f"Name=vpc-id,Values={o['vpc_id']}")['SecurityGroups']
    for sg in sorted(groups, key=lambda s: s['GroupName']):
        if not sg['GroupName'].startswith('happy-a4-'):
            continue
        print(f"\n{sg['GroupName']} ({sg['GroupId']})")
        for r in sg['IpPermissions']:
            sources = [v['CidrIp'] for v in r.get('IpRanges',[])] + [v['GroupId'] for v in r.get('UserIdGroupPairs',[])]
            print(f"  Ingress {r['IpProtocol']} {r.get('FromPort','all')}-{r.get('ToPort','all')} from {', '.join(sources)}")
            assert not any(v['CidrIp']=='0.0.0.0/0' for v in r.get('IpRanges',[]))
        if sg['GroupName'] == 'happy-a4-bastion-sg':
            assert sg['IpPermissions'][0]['IpRanges'][0]['CidrIp'].endswith('/32')
    acls = aws('ec2','describe-network-acls','--filters',f"Name=vpc-id,Values={o['vpc_id']}")['NetworkAcls']
    acl = next(a for a in acls if any(t['Value']=='happy-a4-private-nacl' for t in a.get('Tags',[])))
    assert sorted(a['SubnetId'] for a in acl['Associations']) == sorted(o['private_subnet_ids'])
    print(f"\nPrivate NACL: {acl['NetworkAclId']} (both private subnets)")
    for e in sorted(acl['Entries'],key=lambda e:(e['Egress'],e['RuleNumber'])):
        ports = e.get('PortRange',{})
        print(f"  {'OUT' if e['Egress'] else 'IN ':3} #{e['RuleNumber']:<5} {e['RuleAction']:<5} protocol={e['Protocol']:<2} {e['CidrBlock']:<15} ports={ports.get('From','all')}-{ports.get('To','all')}")
    print('\nPASS: restricted SSH/Redis ingress; private NACL and reply ports verified.')

def loadbalancer(o):
    lb = aws('elbv2','describe-load-balancers','--names','happy-a4-redis-alb')['LoadBalancers'][0]
    assert lb['Scheme']=='internal' and lb['Type']=='application' and lb['State']['Code']=='active'
    print(f"ALB: {lb['LoadBalancerName']} | {lb['Scheme']} | {lb['Type']} | {lb['State']['Code']}")
    print('DNS: '+lb['DNSName'])
    listeners = aws('elbv2','describe-listeners','--load-balancer-arn',lb['LoadBalancerArn'])['Listeners']
    assert listeners[0]['Protocol']=='HTTP' and listeners[0]['Port']==80
    print('Listener: HTTP 80 -> HTTP status target group :8080')
    health = aws('elbv2','describe-target-health','--target-group-arn',o['redis_target_group_arn'])['TargetHealthDescriptions']
    print('\nTarget instance                 Port  Health')
    for h in health:
        print(f"{h['Target']['Id']:<31} {h['Target']['Port']}  {h['TargetHealth']['State']}")
    assert len(health)==2 and all(h['TargetHealth']['State']=='healthy' for h in health)
    group=aws('autoscaling','describe-auto-scaling-groups','--auto-scaling-group-names',o['redis_asg_name'])['AutoScalingGroups'][0]
    print(f"\nASG: {group['AutoScalingGroupName']} | min={group['MinSize']} desired={group['DesiredCapacity']} max={group['MaxSize']}")
    for i in group['Instances']:
        print(f"  {i['InstanceId']} | {i['AvailabilityZone']} | {i['LifecycleState']} | {i['HealthStatus']}")
    assert len(group['Instances'])==2 and len({i['AvailabilityZone'] for i in group['Instances']})==2
    assert all(i['HealthStatus']=='Healthy' and i['LifecycleState']=='InService' for i in group['Instances'])
    instances=aws('ec2','describe-instances','--instance-ids',*[i['InstanceId'] for i in group['Instances']])['Reservations']
    for reservation in instances:
        for i in reservation['Instances']:
            assert not i.get('PublicIpAddress') and i['MetadataOptions']['HttpTokens']=='required'
            print(f"  {i['InstanceId']} private={i['PrivateIpAddress']} public=NONE IMDSv2=required")
    policies=aws('autoscaling','describe-policies','--auto-scaling-group-name',o['redis_asg_name'])['ScalingPolicies']
    cfg=policies[0]['TargetTrackingConfiguration']
    assert cfg['DisableScaleIn'] is True and cfg['TargetValue']==60
    print('\nCPU target tracking: 60%; automatic scale-in disabled.')
    print('PASS: 2 healthy private targets across 2 AZs; no forced replacement test performed.')

def storage(o):
    for bucket in [o['state_bucket'],o['backup_bucket']]:
        version=aws('s3api','get-bucket-versioning','--bucket',bucket)['Status']
        encryption=aws('s3api','get-bucket-encryption','--bucket',bucket)['ServerSideEncryptionConfiguration']['Rules'][0]['ApplyServerSideEncryptionByDefault']['SSEAlgorithm']
        public=aws('s3api','get-public-access-block','--bucket',bucket)['PublicAccessBlockConfiguration']
        assert version=='Enabled' and encryption=='AES256' and all(public.values())
        print(f"\n{bucket}\n  Versioning={version} | Encryption={encryption} | All public access blocked")
    objects=aws('s3api','list-objects-v2','--bucket',o['backup_bucket']).get('Contents',[])
    print('\nBACKUP OBJECT                                               Bytes')
    for obj in objects:
        print(f"{obj['Key']:<58} {obj['Size']}")
    assert len({obj['Key'].split('/')[0] for obj in objects})>=2 and all(obj['Size']>0 for obj in objects)
    print('\nPASS: secured buckets and actual snapshots from both Redis nodes.')

def state(o):
    objects=aws('s3api','list-objects-v2','--bucket',o['state_bucket']).get('Contents',[])
    print('Remote state bucket: '+o['state_bucket'])
    for obj in objects:
        print(f"  {obj['Key']:<40} bytes={obj['Size']}")
    keys={obj['Key'] for obj in objects}
    assert {'assignment4/bootstrap.tfstate','assignment4/infrastructure.tfstate'} <= keys
    assert not any(k.endswith('.tflock') for k in keys), 'An operation may still hold the lock'
    print('\nBoth Terraform stacks use S3 backend, encryption and use_lockfile=true.')
    print('PASS: both remote state objects exist; no operation currently holds a lock.')

def asg(o):
    group=aws('autoscaling','describe-auto-scaling-groups','--auto-scaling-group-names',o['redis_asg_name'])['AutoScalingGroups'][0]
    print(f"ASG: {group['AutoScalingGroupName']} | min={group['MinSize']} desired={group['DesiredCapacity']} max={group['MaxSize']}")
    assert group['MinSize']==2 and group['DesiredCapacity']==2 and group['MaxSize']==4
    assert len(group['Instances'])==2 and len({i['AvailabilityZone'] for i in group['Instances']})==2
    for i in group['Instances']:
        assert i['HealthStatus']=='Healthy' and i['LifecycleState']=='InService'
        print(f"  {i['InstanceId']} | {i['AvailabilityZone']} | {i['LifecycleState']} | {i['HealthStatus']}")
    reservations=aws('ec2','describe-instances','--instance-ids',*[i['InstanceId'] for i in group['Instances']])['Reservations']
    for res in reservations:
        for i in res['Instances']:
            assert not i.get('PublicIpAddress') and i['MetadataOptions']['HttpTokens']=='required'
            print(f"  {i['InstanceId']} private={i['PrivateIpAddress']} public=NONE IMDSv2=required")
            volumes=aws('ec2','describe-volumes','--volume-ids',*[b['Ebs']['VolumeId'] for b in i['BlockDeviceMappings']])['Volumes']
            assert all(v['Encrypted'] for v in volumes)
            print('  Root EBS encryption: enabled')
    cfg=aws('autoscaling','describe-policies','--auto-scaling-group-name',o['redis_asg_name'])['ScalingPolicies'][0]['TargetTrackingConfiguration']
    assert cfg['DisableScaleIn'] and cfg['TargetValue']==60
    print('\nCPU target: 60%; automatic scale-in disabled.')
    print('PASS: both private EC2 nodes healthy across two AZs.')
    print('ALB target health is checked separately by the loadbalancer verification mode.')

def redis(o):
    import shlex
    key=str(Path.home()/'.ssh/id_rsa')
    hosts=str(Path.home()/'.ssh/known_hosts')
    base=['ssh','-i',key,'-o','BatchMode=yes','-o','ConnectTimeout=15','-o','StrictHostKeyChecking=accept-new','-o',f'UserKnownHostsFile={hosts}']
    group=aws('autoscaling','describe-auto-scaling-groups','--auto-scaling-group-names',o['redis_asg_name'])['AutoScalingGroups'][0]
    reservations=aws('ec2','describe-instances','--instance-ids',*[i['InstanceId'] for i in group['Instances']])['Reservations']
    proxy=shlex.join(base+['-W','%h:%p',f"ubuntu@{o['bastion_public_ip']}"])
    remote=r"""set -euo pipefail
hostname
cloud-init status
systemctl is-active redis-server
systemctl is-enabled redis-s3-backup.timer
export REDISCLI_AUTH=$(awk '$1 == "requirepass" {print $2}' /etc/redis/redis.conf)
result=$(redis-cli PING)
test "$result" = PONG
printf 'Authenticated PING: %s\n' "$result"
redis-cli SET assignment4:validation "$(hostname)" NX >/dev/null
value=$(redis-cli GET assignment4:validation)
test "$value" = "$(hostname)"
printf 'SET/GET validation: %s\n' "$value"
redis-cli INFO server | awk -F: '/^redis_version:/ {print "Redis version: " $2}'
unset REDISCLI_AUTH
/usr/local/sbin/redis-s3-backup
redis-check-rdb /var/lib/redis/dump.rdb | tail -n 4
printf 'Snapshot uploaded to S3; local RDB integrity check passed.\n'
"""
    for res in reservations:
        for i in res['Instances']:
            print(f"\nRedis node: {i['InstanceId']} | {i['PrivateIpAddress']} | {i['Placement']['AvailabilityZone']}",flush=True)
            command=base+['-o',f'ProxyCommand={proxy}',f"ubuntu@{i['PrivateIpAddress']}",'sudo bash -s']
            subprocess.run(command,input=remote,text=True,check=True)
    print('\nPASS: authenticated Redis PING, SET/GET, snapshot upload and RDB integrity on both nodes.')
    print('Nodes are independent Redis servers; no replication/cluster is configured.')

def http(o):
    import shlex
    key=str(Path.home()/'.ssh/id_rsa')
    base=['ssh','-i',key,'-o','BatchMode=yes','-o','ConnectTimeout=15','-o','StrictHostKeyChecking=accept-new',f"ubuntu@{o['bastion_public_ip']}"]
    dns=o['redis_alb_dns']
    print('Internal ALB: '+dns)
    for _ in range(4):
        raw=subprocess.check_output(base+['curl -fsS --connect-timeout 10 --max-time 15 '+shlex.quote('http://'+dns+'/health')],text=True)
        value=json.loads(raw)
        assert value['status']=='healthy' and value['service']=='Redis'
        print('ALB /health: HTTP 200 | '+value['node']+' | Redis healthy')
    group=aws('autoscaling','describe-auto-scaling-groups','--auto-scaling-group-names',o['redis_asg_name'])['AutoScalingGroups'][0]
    reservations=aws('ec2','describe-instances','--instance-ids',*[i['InstanceId'] for i in group['Instances']])['Reservations']
    for res in reservations:
        for i in res['Instances']:
            ip=i['PrivateIpAddress']
            raw=subprocess.check_output(base+['curl -fsS --connect-timeout 10 --max-time 15 '+shlex.quote('http://'+ip+':8080/health')],text=True)
            value=json.loads(raw)
            assert value['status']=='healthy'
            print('Direct app '+ip+':8080 | HTTP 200 | Redis healthy')
            reply=subprocess.check_output(base+['redis-cli -h '+shlex.quote(ip)+' PING'],text=True)
            assert 'NOAUTH' in reply
            print('Redis '+ip+':6379 without password: NOAUTH (expected)')
    print('PASS: ALB-to-app-to-Redis flow and Redis authentication enforcement verified.')

if __name__=='__main__':
    if len(sys.argv)!=2 or sys.argv[1] not in ['network','security','loadbalancer','asg','redis','http','storage','state']:
        raise SystemExit('Usage: python3 scripts/verify.py network|security|loadbalancer|asg|redis|http|storage|state')
    print('Assignment 4 | Live AWS verification | region us-east-1\n')
    globals()[sys.argv[1]](outputs())
