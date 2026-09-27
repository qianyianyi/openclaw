#!/bin/bash
# Komari-agent fix script
SVC_PATH="/etc/systemd/system/komari-agent.service"
WORK_DIR="/root/komari-gcp"
AGENT_BIN="${WORK_DIR}/agent"

# 停止旧服务，清理旧文件
systemctl stop komari-agent 2>/dev/null
rm -f "${SVC_PATH}"

# 写入新service单元
cat > "${SVC_PATH}" <<EOF
[Unit]
Description=Komari Agent
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=${WORK_DIR}
ExecStart=${AGENT_BIN} -e http://agent.statues.eu.cc:25774 -t od3-U6xVolUxaCfi
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 赋权，重载systemd
chmod 644 "${SVC_PATH}"
chmod +x "${AGENT_BIN}"
systemctl daemon-reload

# 启用并启动
systemctl enable komari-agent.service
systemctl start komari-agent.service

# 输出状态
echo "===== 服务当前状态 ====="
systemctl status komari-agent.service
