#!/bin/bash
# Container equivalent of wazuh-agent-ci.yaml.tpl.
# Rendered by Terraform templatefile(): wazuh_server is filled in at plan time.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

# --- packages ---
# The VM image already ships sshd, sudo and rsyslog; ubuntu:latest does not.
apt-get update
apt-get install -y ca-certificates curl gnupg openssh-server rsyslog sudo

# --- user ---
id ubuntu >/dev/null 2>&1 || useradd --create-home ubuntu
usermod --shell /bin/bash ubuntu
echo 'ubuntu:ubuntu' | chpasswd
echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/90-ubuntu
chmod 440 /etc/sudoers.d/90-ubuntu

# --- sshd config ---
echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config.d/00-password-auth.conf
mkdir -p /run/sshd

# --- syslog ---
# There is no journald here, so rsyslog writes the sshd events to auth.log.
touch /var/log/auth.log
chown syslog:adm /var/log/auth.log
rm -f /run/rsyslogd.pid
rsyslogd

# --- wazuh agent ---
curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --batch --yes --dearmor -o /usr/share/keyrings/wazuh.gpg
chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list
apt-get update
WAZUH_MANAGER="${wazuh_server}" apt-get install -y wazuh-agent
apt-mark hold wazuh-agent

# Make sure the agent reads auth.log, whatever the installer detected.
if ! grep -q '/var/log/auth.log' /var/ossec/etc/ossec.conf; then
  cat >> /var/ossec/etc/ossec.conf <<'CONF'

<ossec_config>
  <localfile>
    <log_format>syslog</log_format>
    <location>/var/log/auth.log</location>
  </localfile>
</ossec_config>
CONF
fi

/var/ossec/bin/wazuh-control start

# sshd starts last, so the agent is running before the msf container sees port 22.
# It stays in the foreground to keep the container alive.
exec /usr/sbin/sshd -D
