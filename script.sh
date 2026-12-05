#!/bin/bash
set -e
echo "===== Debian 1G 小盘精简一键脚本 ====="

# 1. apt 配置，不装推荐包
cat > /etc/apt/apt.conf.d/02norecommends <<'EOF'
APT::Install-Recommends "false";
APT::Install-Suggests "false";
EOF

# 2. dpkg 过滤，后续不装文档、多余语言
cat > /etc/dpkg/dpkg.cfg.d/01trim <<'EOF'
path-exclude /usr/share/doc/*
path-exclude /usr/share/man/*
path-exclude /usr/share/info/*
path-exclude /usr/share/locale/[a-z]*
path-include /usr/share/locale/en*
EOF

# 3. 只保留 en_US.UTF-8 locale
cat > /etc/locale.gen <<'EOF'
en_US.UTF-8 UTF-8
EOF
locale-gen
update-locale LANG=en_US.UTF-8

# 4. journal 日志限制，先建目录
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/00size.conf <<'EOF'
[Journal]
SystemMaxUse=50M
EOF
systemctl restart systemd-journald

# 5. /tmp 挂载 tmpfs
if ! grep -q '^tmpfs /tmp' /etc/fstab; then
cat >> /etc/fstab <<'EOF'
tmpfs /tmp tmpfs defaults,size=128M,nosuid,nodev 0 0
EOF
fi
mount /tmp 2>/dev/null || mount -o remount /tmp

# 6. 清理现有垃圾
apt autoremove -y
apt autoclean
apt clean
journalctl --vacuum-size=50M
rm -rf /usr/share/doc/* /usr/share/man/* /usr/share/info/* 2>/dev/null
rm -rf /root/.cache/* 2>/dev/null

# 7. 安装每日自动清理定时任务
cat > /usr/local/bin/cleanup.sh <<'EOF'
#!/bin/bash
set -e
apt autoremove -y
apt autoclean
apt clean
journalctl --vacuum-size=50M
rm -rf /root/.cache/* 2>/dev/null
EOF
chmod +x /usr/local/bin/cleanup.sh

cat > /etc/systemd/system/cleanup.service <<'EOF'
[Unit]
Description=Disk Cleanup

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cleanup.sh
EOF

cat > /etc/systemd/system/cleanup.timer <<'EOF'
[Unit]
Description=Daily Cleanup Timer

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl daemon-reload
systemctl enable --now cleanup.timer

echo -e "\n===== 完成，磁盘结果 ====="
df -h /
df -h /tmp
journalctl --disk-usage
systemctl list-timers cleanup.timer
