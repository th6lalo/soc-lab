#!/usr/bin/env bash
#
# simulate-ssh-bruteforce.sh
# Simulate an SSH brute-force attack to test the lab's Wazuh detection.
# (The attempts in INC-001 were typed manually; this script automates the same test.)
#
# !!! Use ONLY against machines you own, in a controlled lab. !!!
#
# Makes N SSH login attempts with wrong passwords, which Wazuh detects as a
# brute-force pattern (rules 5503 / 5710 / 2502, MITRE T1110).
#
# Dependency: sshpass (feeds the wrong password non-interactively)
#   macOS:  brew install sshpass
#   Linux:  sudo apt install sshpass
#
# Usage:
#   ./simulate-ssh-bruteforce.sh [host] [port] [user] [attempts]
# Defaults target the lab via its NAT port-forward:
#   ./simulate-ssh-bruteforce.sh localhost 2222 hacker 5

set -euo pipefail

HOST="${1:-localhost}"
PORT="${2:-2222}"
USER_NAME="${3:-hacker}"
ATTEMPTS="${4:-5}"

if ! command -v sshpass >/dev/null 2>&1; then
  echo "[!] sshpass not found. Install it: brew install sshpass  (or)  sudo apt install sshpass" >&2
  exit 1
fi

echo "[*] Simulating SSH brute force -> ${USER_NAME}@${HOST}:${PORT} (${ATTEMPTS} attempts)"
echo "[*] Only run this against your own lab machines."

for i in $(seq 1 "${ATTEMPTS}"); do
  echo "[*] Attempt ${i}/${ATTEMPTS}..."
  sshpass -p "wrong-password-${i}" ssh \
    -o PreferredAuthentications=password \
    -o PubkeyAuthentication=no \
    -o StrictHostKeyChecking=no \
    -o ConnectTimeout=5 \
    -p "${PORT}" "${USER_NAME}@${HOST}" exit 2>/dev/null || true
done

echo
echo "[*] Done. Check detection:"
echo "    - Dashboard: Threat intelligence -> Threat Hunting -> search 'sshd'"
echo "    - On server: sudo tail -n 30 /var/ossec/logs/alerts/alerts.log"
