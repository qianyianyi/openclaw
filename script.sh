#!/bin/bash
set -e

echo "===== 清理已存在 man doc info ====="
rm -rf /usr/share/man/*
rm -rf /usr/share/doc/*
rm -rf /usr/share/info/*

echo "===== 写入 dpkg 排除规则，后续安装不再写入 ====="
cat > /etc/dpkg/dpkg.cfg.d/01nodocs <<'CONF'
path-exclude /usr/share/man/*
path-exclude /usr/share/doc/*
path-exclude /usr/share/info/*
CONF

echo "===== 完成，查看根盘占用 ====="
df -h /
