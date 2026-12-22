#!/bin/bash
# Prepares a fresh Amazon Linux 2023 instance. Run once: sudo bash scripts/setup-ec2.sh
set -euo pipefail

# 2 GB swap file: the instance has only 2 GB of memory.
if [ ! -f /swapfile ]; then
    dd if=/dev/zero of=/swapfile bs=1M count=2048
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile
    echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# Jenkins takes its node offline when /tmp has less than 1 GiB free. /tmp is
# half of memory by default (955 MiB here), so give it 2 GiB, backed by swap.
mkdir -p /etc/systemd/system/tmp.mount.d
cat > /etc/systemd/system/tmp.mount.d/size.conf <<'EOF'
[Mount]
Options=mode=1777,strictatime,nosuid,nodev,size=2G,nr_inodes=1m
EOF
systemctl daemon-reload
mount -o remount,size=2G /tmp

# Java 21 runs Jenkins, Java 17 builds and tests the app.
curl -fsSL -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
dnf install -y git fontconfig java-21-amazon-corretto-headless java-17-amazon-corretto-devel maven docker ansible
dnf install -y jenkins

systemctl enable --now docker
usermod -aG docker jenkins      # lets the pipeline use Docker without sudo

mkdir -p /etc/systemd/system/jenkins.service.d
cat > /etc/systemd/system/jenkins.service.d/override.conf <<'EOF'
[Service]
Environment="JAVA_HOME=/usr/lib/jvm/java-21-amazon-corretto.x86_64"
Environment="JAVA_OPTS=-Djava.awt.headless=true -Xmx512m"
EOF
systemctl daemon-reload
systemctl enable --now jenkins
echo "Setup finished."
