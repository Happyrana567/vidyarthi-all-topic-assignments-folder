#!/usr/bin/env python3
"""AWS CLI-backed AMI creation, rolling deployment and explicit rollback.
Defaults to a read-only plan; --apply is required to change AWS resources.
"""
import argparse, datetime, json, pathlib, subprocess, time

p = argparse.ArgumentParser(description=__doc__)
p.add_argument('action', choices=['image', 'release', 'deploy', 'rollback', 'status'])
p.add_argument('--region', default='us-east-1')
p.add_argument('--account', required=True)
p.add_argument('--project', default='AWS35-Happyrana567-20260925')
p.add_argument('--asg', default='happy-a23-nginx')
p.add_argument('--instance')
p.add_argument('--name')
p.add_argument('--version', help='Explicit numeric launch-template version for deploy/rollback')
p.add_argument('--apply', action='store_true')
p.add_argument('--timeout', type=int, default=1800)
p.add_argument('--record', type=pathlib.Path, default=pathlib.Path('deployment-record.json'))
a = p.parse_args()

def aws(service, operation, **args):
    cmd = ['aws', service, operation, '--region', a.region, '--output', 'json', '--no-cli-pager']
    if args:
        cmd += ['--cli-input-json', json.dumps(args)]
    r = subprocess.run(cmd, text=True, capture_output=True, check=True)
    return json.loads(r.stdout) if r.stdout.strip() else {}

def owned(resource):
    if not any(t['Key'] == 'Project' and t['Value'] == a.project for t in resource.get('Tags', [])):
        raise SystemExit('Refusing resource without the expected Project tag')

def emit(value):
    print(json.dumps(value, indent=2), flush=True)

identity = aws('sts', 'get-caller-identity')
if identity['Account'] != a.account:
    raise SystemExit('AWS account mismatch')
if a.timeout < 60:
    raise SystemExit('Timeout must be at least 60 seconds')

if a.action in ['image', 'release']:
    publish_group = None
    if a.action == 'release':
        publish_group = aws('autoscaling', 'describe-auto-scaling-groups', AutoScalingGroupNames=[a.asg])['AutoScalingGroups'][0]
        owned(publish_group)
        owned(aws('ec2', 'describe-launch-templates', LaunchTemplateIds=[publish_group['LaunchTemplate']['LaunchTemplateId']])['LaunchTemplates'][0])
    if not a.instance or not a.name:
        p.error('image/release requires --instance and --name')
    instance = aws('ec2', 'describe-instances', InstanceIds=[a.instance])['Reservations'][0]['Instances'][0]
    owned(instance)
    if instance['State']['Name'] not in ['running', 'stopped']:
        raise SystemExit('Source instance must be running or stopped')
    tag = [{'Key': 'Project', 'Value': a.project}, {'Key': 'Name', 'Value': a.name}, {'Key': 'Assignment', 'Value': '3'}]
    request = {'InstanceId': a.instance, 'Name': a.name, 'Description': 'Assignment versioned NGINX image',
               'TagSpecifications': [{'ResourceType': t, 'Tags': tag} for t in ['image', 'snapshot']]}
    emit({'apply': a.apply, 'operation': 'create-image', 'request': request,
          'publish_to_asg': a.asg if publish_group else None,
          'note': 'For release, create an AMI, publish a new launch-template version and roll the ASG. AWS may reboot the source for a consistent image. No extra AMI is created in plan mode.'})
    if not a.apply:
        raise SystemExit(0)
    image = aws('ec2', 'create-image', **request)['ImageId']
    deadline = time.monotonic() + a.timeout
    while time.monotonic() < deadline:
        data = aws('ec2', 'describe-images', ImageIds=[image])['Images'][0]
        if data['State'] == 'available':
            emit({'ImageId': image, 'State': 'available'}); break
        if data['State'] == 'failed':
            raise SystemExit('AMI failed: ' + json.dumps(data.get('StateReason')))
        time.sleep(15)
    else:
        raise SystemExit('Timed out waiting for AMI; it was not deleted. Inspect ' + image)
    if publish_group:
        a.version = str(aws('ec2', 'create-launch-template-version',
            LaunchTemplateId=publish_group['LaunchTemplate']['LaunchTemplateId'],
            SourceVersion=publish_group['LaunchTemplate']['Version'],
            VersionDescription=a.name, LaunchTemplateData={'ImageId': image})['LaunchTemplateVersion']['VersionNumber'])
        a.action = 'deploy'

if a.action != 'image':
    groups = aws('autoscaling', 'describe-auto-scaling-groups', AutoScalingGroupNames=[a.asg])['AutoScalingGroups']
    if len(groups) != 1:
        raise SystemExit('Expected exactly one ASG')
    group = groups[0]; owned(group)
    if a.action == 'status':
        emit({'group': group, 'refreshes': aws('autoscaling', 'describe-instance-refreshes', AutoScalingGroupName=a.asg)})
        raise SystemExit(0)
    if not a.version or not a.version.isdigit() or int(a.version) < 1:
        p.error('deploy/rollback requires a positive numeric --version; $Latest/$Default are refused')
    if 'LaunchTemplate' not in group:
        raise SystemExit('This utility requires a direct launch template, not a mixed-instances policy')
    template = group['LaunchTemplate']['LaunchTemplateId']
    owned(aws('ec2', 'describe-launch-templates', LaunchTemplateIds=[template])['LaunchTemplates'][0])
    version = aws('ec2', 'describe-launch-template-versions', LaunchTemplateId=template, Versions=[a.version])['LaunchTemplateVersions'][0]
    ami = version['LaunchTemplateData']['ImageId']
    image = aws('ec2', 'describe-images', ImageIds=[ami], Owners=[a.account])['Images']
    if len(image) != 1 or image[0]['State'] != 'available':
        raise SystemExit('Target AMI must be owned by this account and available')
    owned(image[0])
    active = aws('autoscaling', 'describe-instance-refreshes', AutoScalingGroupName=a.asg)['InstanceRefreshes']
    if any(r['Status'] in ['Pending', 'InProgress', 'Cancelling', 'RollbackInProgress', 'Baking'] for r in active):
        raise SystemExit('A refresh is already active; inspect it before starting another')
    request = {'AutoScalingGroupName': a.asg, 'Strategy': 'Rolling',
               'DesiredConfiguration': {'LaunchTemplate': {'LaunchTemplateId': template, 'Version': a.version}},
               'Preferences': {'MinHealthyPercentage': 50, 'MaxHealthyPercentage': 100,
                               'InstanceWarmup': 60, 'SkipMatching': True, 'AutoRollback': True}}
    record = {'at': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'action': a.action,
              'account': a.account, 'previous_configuration': group['LaunchTemplate'], 'request': request}
    emit({'apply': a.apply, **record})
    if not a.apply:
        raise SystemExit(0)
    # Refuse to overwrite an existing audit file; choose a new --record for each operation.
    with a.record.open('x') as f:
        json.dump(record, f, indent=2)
    refresh = aws('autoscaling', 'start-instance-refresh', **request)['InstanceRefreshId']
    record['refresh_id'] = refresh
    a.record.write_text(json.dumps(record, indent=2))
    deadline = time.monotonic() + a.timeout
    while time.monotonic() < deadline:
        r = aws('autoscaling', 'describe-instance-refreshes', AutoScalingGroupName=a.asg, InstanceRefreshIds=[refresh])['InstanceRefreshes'][0]
        emit({'refresh_id': refresh, 'status': r['Status'], 'percent': r.get('PercentageComplete')})
        if r['Status'] == 'Successful':
            final = aws('autoscaling', 'describe-auto-scaling-groups', AutoScalingGroupNames=[a.asg])['AutoScalingGroups'][0]
            targets = [aws('elbv2', 'describe-target-health', TargetGroupArn=tg) for tg in final['TargetGroupARNs']]
            ids = {i['InstanceId'] for i in final['Instances'] if i['LifecycleState'] == 'InService'}
            healthy = all(any(t['Target']['Id'] == instance and t['TargetHealth']['State'] == 'healthy'
                              for t in h['TargetHealthDescriptions']) for h in targets for instance in ids)
            record.update(result=r, group=final, target_health=targets)
            a.record.write_text(json.dumps(record, indent=2))
            if len(ids) != final['DesiredCapacity'] or not targets or not healthy:
                raise SystemExit('Refresh finished but final target health/capacity verification failed')
            emit({'verified': True, 'version': a.version, 'healthy_instances': sorted(ids)}); break
        if r['Status'] in ['Failed', 'Cancelled', 'RollbackSuccessful', 'RollbackFailed']:
            record['result'] = r; a.record.write_text(json.dumps(record, indent=2))
            raise SystemExit('Requested deployment did not succeed: ' + r['Status'])
        time.sleep(15)
    else:
        raise SystemExit('Timed out; refresh remains under AWS control. Inspect status; do not start another blindly.')
