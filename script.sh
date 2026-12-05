#!/bin/bash
set -e

echo "===== 保留 en_US.UTF-8，清理其余 locale ====="
# 只保留 en_US.UTF-8
cat > /etc/locale.gen <<'CONF'
en_US.UTF-8 UTF-8
CONF

locale-gen
update-locale LANG=en_US.UTF-8

echo "===== 删除多余 locale 归档文件 ====="
rm -rf /usr/share/locale/*
# 保留基础的，避免部分程序报错
mkdir -p /usr/share/locale/en/LC_MESSAGES

echo "===== 完成，查看根盘 ====="
df -h /
