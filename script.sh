#!/bin/bash
set -e

# 先删除现有 locale 翻译文件
rm -rf /usr/share/locale/*

# dpkg 规则：解压时跳过其他语言翻译
cat > /etc/dpkg/dpkg.cfg.d/01nolocale <<'CONF'
path-exclude /usr/share/locale/[a-z]*
path-include /usr/share/locale/en*
CONF

# 只保留 en_US.UTF-8
cat > /etc/locale.gen <<'CONF'
en_US.UTF-8 UTF-8
CONF
locale-gen
update-locale LANG=en_US.UTF-8

echo "完成，查看根盘"
df -h /
