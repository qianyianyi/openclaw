#!/bin/bash
set -e

echo "===== 配置 /tmp 为 tmpfs ====="
grep -q '^tmpfs /tmp' /etc/fstab || cat >> /etc/fstab <<'EOF'
tmpfs /tmp tmpfs defaults,size=128M,nosuid,nodev 0 0
EOF

# 立即挂载生效
mount -o remount /tmp || mount /tmp

echo "===== 验证 ====="
df -h /tmp
df -h /
