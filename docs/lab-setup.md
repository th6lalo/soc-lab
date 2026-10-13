# Lab setup & architecture

How this SOC lab is built, how its components fit together, and the problems solved along
the way.

## Environment

| Component | Detail |
|-----------|--------|
| Host | MacBook Air (Apple Silicon M1), 16 GB RAM, macOS |
| Hypervisor | VirtualBox (Apple Silicon build) |
| SIEM VM | `soc-wazuh` — Ubuntu Server 26.04 LTS (ARM64) |
| VM resources | 8 GB RAM, 4 vCPU, 40 GB disk (dynamic), EFI, NAT networking |
| Hostname / user | `wazuh-server` / `najlys` |
| SIEM | Wazuh 4.14 all-in-one |

## Architecture — the three Wazuh components

Wazuh is not a single program; it is three services working together:

| Component | Role | Analogy |
|-----------|------|---------|
| **Wazuh manager** | collects events from agents, runs detection rules, raises alerts | the brain |
| **Wazuh indexer** | stores and searches alerts (OpenSearch-based) | the memory |
| **Wazuh dashboard** | web UI to explore alerts | the eyes |

In this lab all three run on one host (*all-in-one*). The manager also monitors its own
host, which appears as **agent `000`**.

## Data pipeline (how a log becomes an alert)

```
sshd → journald → wazuh-logcollector → wazuh-analysisd
   → /var/ossec/logs/alerts/alerts.json → Filebeat → wazuh-indexer → dashboard
```

Knowing this chain is what makes troubleshooting possible: if an alert is missing from the
dashboard, the break is somewhere along this path (see Troubleshooting). The authoritative
record of generated alerts is `/var/ossec/logs/alerts/alerts.log`.

## Access

The VM uses NAT networking with a port-forward (host `2222` → guest `22`):

```bash
# SSH into the server
ssh -p 2222 najlys@localhost

# Open the dashboard: tunnel host:8443 → guest:443, then browse https://localhost:8443
ssh -p 2222 -L 8443:localhost:443 najlys@localhost
```

Login: `admin` + password from `wazuh-passwords.txt` (never committed — see `.gitignore`).
The dashboard uses a self-signed certificate, so the browser warning is expected in a lab.

## Installation (summary)

```bash
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a        # -a = all-in-one
```

> Lesson learned: run long installs inside `tmux`, so a dropped SSH session doesn't kill
> the install process.

## Troubleshooting — problems solved during the build

Real failures hit while standing this up, and how they were diagnosed and fixed. This is
the part that mirrors actual SOC / sysadmin work: read the logs, find the root cause, make
the fix durable.

### 1. VM won't boot — `VERR_FILE_NOT_FOUND`
VirtualBox's new-VM wizard registered the VM but never created the `.vdi` disk file.
**Fix:** manually create and attach a new virtual disk (Settings → Storage).

### 2. Install fails at the package mirror — clock skew
The installer rejected the repository because the VM clock was ~16 min behind, making
signed release files look "not valid yet".
**Fix:** continue the install from the ISO; on first boot `systemd-timesyncd` synced the
clock and `apt` worked normally. *Takeaway: a wrong clock breaks signatures and
certificates — a recurring theme in security.*

### 3. Dashboard install killed — Out Of Memory (OOM)
With 5.3 GB RAM, starting indexer + manager + dashboard together exhausted memory; the OOM
killer dropped the SSH session, which killed the foreground install script.
**Fix:** raise VM RAM to 8 GB, then finish only the dashboard without re-doing the healthy
components:
```bash
sudo dpkg --configure -a                               # unblock the interrupted dpkg state
sudo bash wazuh-install.sh -wd wazuh-dashboard -o -fd  # install dashboard only (force)
sudo bash wazuh-install.sh -s                          # initialize indexer cluster security
sudo systemctl restart wazuh-dashboard
```

### 4. Indexer fails on cold boot — missing log directory
After a reboot `wazuh-indexer` would not start. The loud error blamed the JVM ("Could not
create the Java Virtual Machine"), but the real cause was one line up:
`/var/log/wazuh-indexer/gc.log: No such file or directory` — the log directory was gone, so
the JVM refused to start.
**Fix:** recreate the directory and make it survive reboots with systemd-tmpfiles:
```bash
echo 'd /var/log/wazuh-indexer 0750 wazuh-indexer wazuh-indexer -' \
  | sudo tee /etc/tmpfiles.d/wazuh-indexer.conf
sudo systemd-tmpfiles --create /etc/tmpfiles.d/wazuh-indexer.conf
```
*Takeaway: read the whole log — the loudest error is often a symptom, not the cause.*

### 5. Services don't auto-start after reboot
`wazuh-manager` was `disabled` and `filebeat` was `inactive`, so alerts were generated but
never shipped to the indexer (dashboard looked empty despite a healthy indexer).
**Fix:**
```bash
sudo systemctl enable --now wazuh-manager filebeat
```
Validated with a hard reset: all four services (`wazuh-indexer`, `wazuh-manager`,
`filebeat`, `wazuh-dashboard`) came up `active` on their own.
