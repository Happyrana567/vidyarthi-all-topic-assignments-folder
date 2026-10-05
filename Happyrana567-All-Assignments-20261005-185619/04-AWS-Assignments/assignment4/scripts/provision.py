#!/usr/bin/env python3
"""Provision the state bucket, infrastructure, and verify the internal ALB."""
import argparse
import ipaddress
import json
import shutil
import subprocess
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BUCKET = 'happy-assignment4-tfstate-178371640161'
REGION = 'us-east-1'
ACCOUNT = '178371640161'


def run(*args, cwd=ROOT):
    subprocess.run(args, cwd=cwd, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--admin-cidr', required=True, help='Administrator public IPv4 /32')
    parser.add_argument('--ssh-public-key', default='~/.ssh/id_rsa.pub')
    args = parser.parse_args()
    try:
        network = ipaddress.ip_network(args.admin_cidr, strict=True)
    except ValueError as error:
        parser.error(str(error))
    if network.version != 4 or network.prefixlen != 32:
        parser.error('--admin-cidr must be an IPv4 /32')
    key = Path(args.ssh_public_key).expanduser().resolve()
    if not key.is_file():
        parser.error('SSH public key does not exist')
    for executable in ['terraform', 'aws']:
        if not shutil.which(executable):
            parser.error(executable + ' is required')
    identity = json.loads(subprocess.check_output(
        ['aws', 'sts', 'get-caller-identity', '--region', REGION, '--output', 'json'], text=True))
    if identity['Account'] != ACCOUNT:
        raise SystemExit('AWS account does not match this assignment.')
    head = subprocess.run(['aws', 's3api', 'head-bucket', '--bucket', BUCKET,
                           '--region', REGION], capture_output=True, text=True)
    if head.returncode:
        if '(404)' not in head.stderr and 'NoSuchBucket' not in head.stderr:
            raise SystemExit('Cannot verify state bucket access: ' + head.stderr)
        # Create the bucket using local state, then migrate it before removing
        # the temporary workspace. A failed migration preserves local state.
        local = Path(tempfile.mkdtemp(prefix='assignment4-bootstrap-'))
        for name in ['main.tf', 'versions.tf', '.terraform.lock.hcl']:
            shutil.copy2(ROOT / 'bootstrap' / name, local / name)
        print('Initial state-bucket bootstrap workspace:', local, flush=True)
        run('terraform', 'init', '-input=false', '-lockfile=readonly', cwd=local)
        run('terraform', 'apply', '-input=false', '-auto-approve', cwd=local)
        shutil.copy2(ROOT / 'bootstrap/backend.tf', local / 'backend.tf')
        run('terraform', 'init', '-input=false', '-migrate-state', '-force-copy', cwd=local)
        shutil.rmtree(local)
    run('terraform', 'init', '-input=false', '-lockfile=readonly', cwd=ROOT / 'bootstrap')
    run('terraform', 'validate', cwd=ROOT / 'bootstrap')
    run('terraform', 'apply', '-input=false', '-auto-approve', cwd=ROOT / 'bootstrap')
    run('terraform', 'init', '-input=false', '-lockfile=readonly')
    run('terraform', 'validate')
    run('terraform', 'apply', '-input=false', '-auto-approve',
        '-var=admin_cidr=' + str(network), '-var=ssh_public_key_path=' + str(key))
    run('python3', str(ROOT / 'scripts/verify.py'), 'network')
    run('python3', str(ROOT / 'scripts/verify.py'), 'security')
    # EC2 capacity can be ready before cloud-init finishes installing Redis.
    # Wait for the HTTP targets rather than failing immediately on first boot.
    deadline = time.monotonic() + 1200
    while True:
        check = subprocess.run(['python3', str(ROOT / 'scripts/verify.py'),
                                'loadbalancer'], cwd=ROOT,
                               capture_output=True, text=True)
        if check.returncode == 0:
            print(check.stdout, end='', flush=True)
            break
        if time.monotonic() >= deadline:
            raise SystemExit('ALB targets did not become healthy:\n' + check.stdout + check.stderr)
        print('Waiting for Redis installation and healthy ALB targets...', flush=True)
        time.sleep(20)
    run('python3', str(ROOT / 'scripts/verify.py'), 'state')


if __name__ == '__main__':
    main()
