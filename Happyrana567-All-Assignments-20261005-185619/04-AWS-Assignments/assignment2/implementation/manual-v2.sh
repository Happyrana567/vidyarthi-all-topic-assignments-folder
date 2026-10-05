set -eu
printf 'Before change: '; cat /etc/aws35-release
curl -fsS http://localhost/health.txt
printf 'V2\n' > /etc/aws35-release
sed -i 's/<head><title>/<head><meta charset="UTF-8"><title>/' /opt/aws35/render.py
python3 /opt/aws35/render.py
printf 'After change: '; curl -fsS http://localhost/version.txt
mkdir -p /opt/aws35/artifacts
tar -czf /opt/aws35/artifacts/release-v2.tar.gz -C / opt/aws35/render.py etc/aws35-release etc/nginx/sites-available/default etc/systemd/system/aws35-backend.service etc/systemd/system/aws35-render.service etc/systemd/system/aws35-render.timer
aws s3 cp /opt/aws35/artifacts/release-v2.tar.gz s3://happy-aws35-178371640161-assets-20260925/artifacts/v2/release.tar.gz --region us-east-1
sha256sum /opt/aws35/artifacts/release-v2.tar.gz
