#!/bin/bash
# Debian 1G小盘优化一键脚本：journald + apt 不装推荐 + 清理定时
set -e

echo "===== 配置 journald 日志限制 ====="
cat > /etc/systemd/journald.conf <<'CONF'
[Journal]
Storage=volatile
SystemMaxUse=20M
SystemMaxFileSize=5M
SystemMaxFiles=4
CONF
systemctl restart systemd-journald
journalctl --disk-usage

echo -e "\n===== 配置 apt 默认不装推荐包 ====="
cat > /etc/apt/apt.conf.d/01norecommends <<'CONF'
APT::Install-Recommends "false";
APT::Install-Suggests "false";
CONF

echo -e "\n===== 写入小盘清理脚本 ====="
cat > /root/small-disk-clean.sh <<'CONF'
#!/bin/bash
apt autoremove -y
apt autoclean
apt clean
echo "[$(date)] 根盘清理完成"
df -h /
CONF
chmod +x /root/small-disk-clean.sh

echo -e "\n===== 添加定时任务 每日凌晨3点清理 ====="
(crontab -l 2>/dev/null; echo "0 3 * * * /root/small-disk-clean.sh >> /var/log/small-clean.log 2>&1") | crontab -

echo -e "\n✅ 全部完成！"
