from aws_ops import *
import urllib.request
keep('operator_ip',lambda:urllib.request.urlopen('https://checkip.amazonaws.com').read().decode().strip())
vpc=keep('vpc',lambda:aws('ec2','create-vpc',CidrBlock='10.0.0.0/16',TagSpecifications=spec('vpc','happy-aws35-vpc'))['Vpc']['VpcId'])
aws('ec2','modify-vpc-attribute',VpcId=vpc,EnableDnsHostnames={'Value':True})
igw=keep('igw',lambda:aws('ec2','create-internet-gateway',TagSpecifications=spec('internet-gateway','happy-aws35-igw'))['InternetGateway']['InternetGatewayId'])
keep('igw_attached',lambda:aws('ec2','attach-internet-gateway',InternetGatewayId=igw,VpcId=vpc) or True)
for name,cidr,az in [('public_a','10.0.1.0/24','us-east-1a'),('public_b','10.0.2.0/24','us-east-1b'),('private_a','10.0.3.0/24','us-east-1a'),('private_b','10.0.4.0/24','us-east-1b')]:
 keep(name,lambda:aws('ec2','create-subnet',VpcId=vpc,CidrBlock=cidr,AvailabilityZone=az,TagSpecifications=spec('subnet','happy-aws35-'+name))['Subnet']['SubnetId'])
for name in ['public','private']:
 rt=keep(name+'_rt',lambda:aws('ec2','create-route-table',VpcId=vpc,TagSpecifications=spec('route-table','happy-aws35-'+name))['RouteTable']['RouteTableId'])
 for az in ['a','b']:keep(name+'_'+az+'_rt_assoc',lambda:aws('ec2','associate-route-table',RouteTableId=rt,SubnetId=s[name+'_'+az])['AssociationId'])
keep('public_default_route',lambda:aws('ec2','create-route',RouteTableId=s['public_rt'],DestinationCidrBlock='0.0.0.0/0',GatewayId=igw))
eip=keep('eip',lambda:aws('ec2','allocate-address',Domain='vpc',TagSpecifications=spec('elastic-ip','happy-aws35-nat'))['AllocationId'])
keep('nat',lambda:aws('ec2','create-nat-gateway',SubnetId=s['public_a'],AllocationId=eip,TagSpecifications=spec('natgateway','happy-aws35-nat'))['NatGateway']['NatGatewayId'])
evidence(1,'01-network-created',{k:v for k,v in s.items() if k!='operator_ip'})
