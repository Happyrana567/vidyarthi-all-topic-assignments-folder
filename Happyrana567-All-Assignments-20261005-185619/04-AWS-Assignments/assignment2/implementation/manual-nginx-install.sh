set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y nginx git awscli python3-boto3 stress-ng apache2-utils
mkdir -p /opt/aws35/site /opt/aws35/source
cd /opt/aws35/source
git clone --depth 1 https://github.com/mdn/beginner-html-site-styled.git
aws sts get-caller-identity
aws s3 cp beginner-html-site-styled/images/firefox-icon.png s3://happy-aws35-178371640161-assets-20260925/assets/image1.png --region us-east-1
# A second genuine Git image is stored separately for path routing.
git clone --depth 1 --filter=blob:none --sparse https://github.com/github/explore.git
git -C explore sparse-checkout set topics/nginx
aws s3 cp explore/topics/nginx/nginx.png s3://happy-aws35-178371640161-assets-20260925/assets/image2.png --region us-east-1
printf 'V1\n' > /etc/aws35-release
cat > /opt/aws35/render.py <<'PY'
import boto3,pathlib,socket,html
root=pathlib.Path('/opt/aws35/site');s3=boto3.client('s3',region_name='us-east-1')
version=pathlib.Path('/etc/aws35-release').read_text().strip()
for path,img in [('index.html','image1.png'),('ninja1/index.html','image1.png'),('ninja2/index.html','image2.png')]:
 url=s3.generate_presigned_url('get_object',Params={'Bucket':'happy-aws35-178371640161-assets-20260925','Key':'assets/'+img},ExpiresIn=3600)
 dest=root/path;dest.parent.mkdir(parents=True,exist_ok=True)
 dest.write_text('<!doctype html><html><head><title>AWS35 '+version+'</title></head><body style="font-family:Arial;margin:60px;background:#eef4fa;color:#172b4d"><h1>NGINX '+version+'</h1><h2>Happy Rana | AWS Assignments</h2><p>Private server: '+socket.gethostname()+'</p><p>NGINX reverse proxy → local application service</p><p>Image fetched directly from private S3 using temporary role credentials.</p><img width="160" src="'+html.escape(url,quote=True)+'"><p>Route: /'+path+'</p></body></html>')
(root/'health.txt').write_text('healthy\n')
(root/'version.txt').write_text(version+'\n')
PY
cat > /etc/systemd/system/aws35-render.service <<'EOF'
[Unit]
Description=Refresh S3 image URLs using EC2 instance profile
After=network-online.target
Wants=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/bin/python3 /opt/aws35/render.py
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/aws35-render.timer <<'EOF'
[Unit]
Description=Refresh expiring S3 URLs
[Timer]
OnBootSec=30
OnUnitActiveSec=15min
[Install]
WantedBy=timers.target
EOF
cat > /etc/systemd/system/aws35-backend.service <<'EOF'
[Unit]
Description=Assignment application behind NGINX
After=network.target aws35-render.service
[Service]
User=www-data
WorkingDirectory=/opt/aws35/site
ExecStart=/usr/bin/python3 -m http.server 8081 --bind 127.0.0.1
Restart=always
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/nginx/sites-available/default <<'EOF'
server {
 listen 80 default_server;
 server_name _;
 add_header X-AWS35-Instance $hostname always;
 location / { proxy_pass http://127.0.0.1:8081; }
}
EOF
systemctl daemon-reload
systemctl enable --now aws35-render.service aws35-render.timer aws35-backend.service nginx
nginx -t
systemctl reload nginx
sleep 3
curl -fsS http://localhost/version.txt
curl -fsS http://localhost/health.txt
aws s3 cp /etc/nginx/sites-available/default s3://happy-aws35-178371640161-assets-20260925/artifacts/v1/nginx.conf --region us-east-1
aws s3 cp /opt/aws35/render.py s3://happy-aws35-178371640161-assets-20260925/artifacts/v1/render.py --region us-east-1
git -C /opt/aws35/source/beginner-html-site-styled rev-parse HEAD
git -C /opt/aws35/source/explore rev-parse HEAD
