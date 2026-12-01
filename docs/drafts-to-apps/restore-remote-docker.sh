#!/bin/sh
# Restores the docker-remote SSH setup after the container was rebuilt.
set -e
D=/config/.claude/ssh
mkdir -p /root/.ssh && chmod 700 /root/.ssh
ln -sf $D/id_ed25519_docker /root/.ssh/id_ed25519_docker
cp $D/id_ed25519_docker.pub /root/.ssh/
cp $D/ssh_config_docker_remote /root/.ssh/config && chmod 600 /root/.ssh/config
(cat $D/known_hosts_docker_remote >> /root/.ssh/known_hosts && sort -u /root/.ssh/known_hosts -o /root/.ssh/known_hosts) 2>/dev/null || true
# Shared Docker tunnel: one SSH connection carries all parallel docker traffic.
S=/config/.claude/ssh/docker.sock
rm -f $S
ssh -f -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=20 -o ServerAliveCountMax=6 -o StreamLocalBindUnlink=yes -L $S:/var/run/docker.sock docker-remote || true
