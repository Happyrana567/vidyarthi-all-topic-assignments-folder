from aws_ops import *
import base64,os,subprocess
vpc=s['vpc'];ip=s['operator_ip']+'/32'
keep('private_default_route',lambda:aws('ec2','create-route',RouteTableId=s['private_rt'],DestinationCidrBlock='0.0.0.0/0',NatGatewayId=s['nat']))
for name in ['bastion','a1-alb','a1-app']:
 keep(name+'_sg',lambda:aws('ec2','create-security-group',GroupName='happy-aws35-'+name,Description='AWS35 assignment '+name,VpcId=vpc,TagSpecifications=spec('security-group','happy-aws35-'+name,'1'))['GroupId'])
for key,group,port,source in [('bastion_ssh','bastion',22,ip),('a1_http','a1-alb',80,ip),('a1_app_http','a1-app',8080,s['a1-alb_sg']),('a1_app_ssh','a1-app',22,s['bastion_sg'])]:
 perm={'IpProtocol':'tcp','FromPort':port,'ToPort':port}
 perm.update({'UserIdGroupPairs':[{'GroupId':source}]} if source.startswith('sg-') else {'IpRanges':[{'CidrIp':source}]})
 keep(key,lambda:aws('ec2','authorize-security-group-ingress',GroupId=s[group+'_sg'],IpPermissions=[perm])['Return'])
role='happy-aws35-ec2'
keep('ec2_role',lambda:aws('iam','create-role',RoleName=role,AssumeRolePolicyDocument=json.dumps({'Version':'2012-10-17','Statement':[{'Effect':'Allow','Principal':{'Service':'ec2.amazonaws.com'},'Action':'sts:AssumeRole'}]}),Tags=tags(role))['Role']['Arn'])
keep('ssm_policy',lambda:aws('iam','attach-role-policy',RoleName=role,PolicyArn='arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore') or True)
keep('profile',lambda:aws('iam','create-instance-profile',InstanceProfileName=role,Tags=tags(role))['InstanceProfile']['Arn'])
keep('profile_role',lambda:aws('iam','add-role-to-instance-profile',InstanceProfileName=role,RoleName=role) or True)
key=pathlib.Path(__file__).parent/'assignment-key'
if not key.exists():subprocess.run(['ssh-keygen','-t','ed25519','-N','','-f',str(key)],check=True,capture_output=True)
keep('key_name',lambda:aws('ec2','import-key-pair',KeyName='happy-aws35-20260925',PublicKeyMaterial=base64.b64encode(key.with_suffix('.pub').read_bytes()).decode(),TagSpecifications=spec('key-pair','happy-aws35-20260925'))['KeyName'])
keep('ubuntu_ami',lambda:sorted(aws('ec2','describe-images',Owners=['099720109477'],Filters=[{'Name':'name','Values':['ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*']},{'Name':'state','Values':['available']}])['Images'],key=lambda i:i['CreationDate'])[-1]['ImageId'])
keep('bastion',lambda:aws('ec2','run-instances',ImageId=s['ubuntu_ami'],InstanceType='t3.micro',MinCount=1,MaxCount=1,KeyName=s['key_name'],IamInstanceProfile={'Name':role},NetworkInterfaces=[{'DeviceIndex':0,'AssociatePublicIpAddress':True,'SubnetId':s['public_a'],'Groups':[s['bastion_sg']]}],MetadataOptions={'HttpTokens':'required'},BlockDeviceMappings=[{'DeviceName':'/dev/sda1','Ebs':{'VolumeSize':12,'VolumeType':'gp3','Encrypted':True}}],TagSpecifications=spec('instance','happy-aws35-bastion','1'))['Instances'][0]['InstanceId'])
keep('a1_tg',lambda:aws('elbv2','create-target-group',Name='happy-a1-spring',Protocol='HTTP',Port=8080,VpcId=vpc,HealthCheckPath='/Spring3HibernateApp/employees.html',HealthCheckIntervalSeconds=15,HealthyThresholdCount=2,UnhealthyThresholdCount=2,Tags=tags('happy-a1-spring','1'))['TargetGroups'][0]['TargetGroupArn'])
keep('a1_alb',lambda:aws('elbv2','create-load-balancer',Name='happy-a1-spring',Subnets=[s['public_a'],s['public_b']],SecurityGroups=[s['a1-alb_sg']],Scheme='internet-facing',Type='application',Tags=tags('happy-a1-spring','1'))['LoadBalancers'][0])
keep('a1_listener',lambda:aws('elbv2','create-listener',LoadBalancerArn=s['a1_alb']['LoadBalancerArn'],Protocol='HTTP',Port=80,DefaultActions=[{'Type':'forward','TargetGroupArn':s['a1_tg']}])['Listeners'][0]['ListenerArn'])
user=(ROOT/'assignment1/implementation/app-user-data.sh').read_bytes()
keep('a1_lt',lambda:aws('ec2','create-launch-template',LaunchTemplateName='happy-a1-spring',VersionDescription='Spring3Hibernate with local MariaDB',LaunchTemplateData={'ImageId':s['ubuntu_ami'],'InstanceType':'t3.small','KeyName':s['key_name'],'IamInstanceProfile':{'Name':role},'SecurityGroupIds':[s['a1-app_sg']],'UserData':base64.b64encode(user).decode(),'MetadataOptions':{'HttpTokens':'required'},'BlockDeviceMappings':[{'DeviceName':'/dev/sda1','Ebs':{'VolumeSize':16,'VolumeType':'gp3','Encrypted':True}}],'TagSpecifications':spec('instance','happy-a1-spring','1')},TagSpecifications=spec('launch-template','happy-a1-spring','1'))['LaunchTemplate']['LaunchTemplateId'])
keep('a1_asg',lambda:aws('autoscaling','create-auto-scaling-group',AutoScalingGroupName='happy-a1-spring',LaunchTemplate={'LaunchTemplateId':s['a1_lt'],'Version':'1'},MinSize=2,DesiredCapacity=2,MaxSize=4,VPCZoneIdentifier=s['private_a']+','+s['private_b'],TargetGroupARNs=[s['a1_tg']],HealthCheckType='ELB',HealthCheckGracePeriod=1200,DefaultInstanceWarmup=120,Tags=[dict(t,PropagateAtLaunch=True) for t in tags('happy-a1-spring','1')]) or 'happy-a1-spring')
keep('a1_cpu_policy',lambda:aws('autoscaling','put-scaling-policy',AutoScalingGroupName=s['a1_asg'],PolicyName='happy-a1-cpu',PolicyType='TargetTrackingScaling',TargetTrackingConfiguration={'PredefinedMetricSpecification':{'PredefinedMetricType':'ASGAverageCPUUtilization'},'TargetValue':60.0,'DisableScaleIn':True})['PolicyARN'])
evidence(1,'02-compute-created',s)
