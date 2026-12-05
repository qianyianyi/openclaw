#!/bin/bash
set -e

# 1. /tmp 配置 tmpfs
if ! grep -q '^tmpfs /tmp' /etc/fstab; then
cat >> /etc/fstab <<'EOF'
tmpfs /tmp tmpfs defaults,size=128M,nosuid,nodev 0 0
EOF
fi
mount /tmp 2>/dev/null || mount -o remount /tmp

# 2. 清理旧内核（保留当前内核）
CUR_KERN=$(uname -r)
OLD_KERN=$(dpkg -l | grep -E 'linux-image-[0-9]' | awk '$2!~/'"$CUR_KERN"'/ {print $2}')
if [ -n "$OLD_KERN" ]; then
    apt remove -y $OLD_KERN
fi
apt autoremove -y

echo "==== 结果 ===="
df -h /
df -h /tmp
