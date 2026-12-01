#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

if [ "$(docker info --format '{{.Swarm.LocalNodeState}}')" != active ]; then
  docker swarm init --advertise-addr 127.0.0.1 --listen-addr 127.0.0.1:2377 --default-addr-pool 10.200.0.0/16
fi

id deploy > /dev/null 2>&1 || useradd -m -s /bin/bash deploy
passwd -l deploy > /dev/null

install -d -m 755 -o root -g root /opt/cicd/projet-ci-cd
install -m 644 -o root -g root stack.yml /opt/cicd/projet-ci-cd/stack.yml
[ -f /opt/cicd/projet-ci-cd/config ] || install -m 644 -o root -g root config.example /opt/cicd/projet-ci-cd/config
install -m 755 -o root -g root cicd-deploy /usr/local/bin/cicd-deploy
install -m 755 -o root -g root cicd-ssh /usr/local/bin/cicd-ssh
echo 'deploy ALL=(root) NOPASSWD: /usr/local/bin/cicd-deploy' > /etc/sudoers.d/cicd-deploy
chmod 440 /etc/sudoers.d/cicd-deploy
visudo -cf /etc/sudoers.d/cicd-deploy > /dev/null
touch /var/log/cicd-deploy.log

install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
if [ -f ci_key.pub ]; then
  echo "restrict,command=\"/usr/local/bin/cicd-ssh\" $(cat ci_key.pub)" > /home/deploy/.ssh/authorized_keys
  chown deploy:deploy /home/deploy/.ssh/authorized_keys
  chmod 600 /home/deploy/.ssh/authorized_keys
fi

if [ ! -e /etc/nginx/sites-enabled/cicd ]; then
  install -m 644 nginx-cicd.conf /etc/nginx/sites-available/cicd
  ln -s /etc/nginx/sites-available/cicd /etc/nginx/sites-enabled/cicd
  nginx -t && systemctl reload nginx
fi
