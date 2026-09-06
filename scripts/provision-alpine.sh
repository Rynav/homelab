#!/bin/sh

set -e

MOTD_URL="https://raw.githubusercontent.com/Rynav/homelab/refs/heads/rework/scripts/motd.sh"
NEW_USER="admin"
GITHUB_KEYS_URL="https://github.com/rynav.keys"

echo "==> [1/11] Enabling community repository..."
sed -i -E 's/^#(.*\/community)$/\1/' /etc/apk/repositories

echo "==> [2/11] Updating and upgrading packages..."
apk update
apk upgrade

echo "==> [3/11] Installing sudo, docker, docker-compose, vim, wget..."
apk add sudo docker docker-compose vim wget

echo "==> [4/11] Enabling wheel group in sudoers..."
sed -i -E 's/^# ?(%wheel ALL=\(ALL:ALL\) ALL)/\1/' /etc/sudoers

echo "==> [5/11] Creating user '${NEW_USER}' (if not present)..."
if id "${NEW_USER}" >/dev/null 2>&1; then
    echo "    User '${NEW_USER}' already exists, skipping creation."
else
    adduser "${NEW_USER}"
fi

echo "==> [6/11] Adding '${NEW_USER}' to wheel and docker groups..."
addgroup "${NEW_USER}" wheel 2>/dev/null || true
addgroup "${NEW_USER}" docker 2>/dev/null || true

echo "==> [7/11] Enabling and starting docker service..."
rc-update add docker default
rc-service docker start

echo "==> [8/11] Checking sshd status..."
if rc-status | grep -q sshd; then
    if rc-status | grep sshd | grep -q started; then
        echo "    sshd is already up, skipping."
    else
        echo "    sshd is present but not started, starting it..."
        rc-service sshd start
    fi
else
    echo "    sshd not found, installing openssh..."
    apk add openssh
    rc-update add sshd default
    rc-service sshd start
fi

echo "==> [9/11] Adding SSH public keys from ${GITHUB_KEYS_URL}..."
USER_HOME=$(getent passwd "${NEW_USER}" | cut -d: -f6)
SSH_DIR="${USER_HOME}/.ssh"
AUTH_KEYS="${SSH_DIR}/authorized_keys"

mkdir -p "${SSH_DIR}"
wget -qO- "${GITHUB_KEYS_URL}" >> "${AUTH_KEYS}"
sort -u "${AUTH_KEYS}" -o "${AUTH_KEYS}"

chown -R "${NEW_USER}:${NEW_USER}" "${SSH_DIR}"
chmod 700 "${SSH_DIR}"
chmod 600 "${AUTH_KEYS}"

echo "==> [10/11] Installing MOTD script..."
wget -O /etc/profile.d/motd.sh "${MOTD_URL}"
chmod +x /etc/profile.d/motd.sh

echo "==> [11/11] Clearing /etc/motd..."
: > /etc/motd

echo "==> Provisioning complete."