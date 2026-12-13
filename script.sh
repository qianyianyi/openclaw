#!/bin/bash
# Ubuntu24.04 自动更新一键脚本：每日凌晨2点自动升级、清理
set -e

apt update -y
apt install -y unattended-upgrades

# 配置 20auto-upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

# 配置更新策略（默认安全源，放开注释可全量更新，谨慎）
cat > /etc/apt/apt.conf.d/50unattended-upgrades <<'EOF'
Unattended-Upgrade::Allowed-Origins {
        "${distro_id}:${distro_codename}-security";
//      "${distro_id}:${distro_codename}";
//      "${distro_id}:${distro_codename}-updates";
//      "${distro_id}:${distro_codename}-proposed";
};
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Automatic-Reboot-Time "02:00";
EOF

# 设置定时：凌晨 02:00 执行升级
mkdir -p /etc/systemd/system/apt-daily-upgrade.timer.d
cat > /etc/systemd/system/apt-daily-upgrade.timer.d/override.conf <<'EOF'
[Timer]
OnCalendar=*-*-* 02:00:00
RandomizedDelaySec=0
EOF

systemctl daemon-reload
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer

echo "✅ 配置完成，测试执行：sudo unattended-upgrades -d"
