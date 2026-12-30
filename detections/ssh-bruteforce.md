# Detection — SSH brute force

How the lab detects SSH password-guessing / brute-force attacks.

## Attack

Repeated SSH authentication attempts against a host — typically automated, guessing
usernames and/or passwords. In INC-001 it was simulated manually: `ssh hacker@localhost` with
wrong passwords, repeated. The same test can be scripted with
[`scripts/simulate-ssh-bruteforce.sh`](../scripts/simulate-ssh-bruteforce.sh).

## Detection logic

This detection uses **Wazuh's built-in ruleset** (no custom rules yet — see the roadmap in
the main README). `sshd` events from `journald` are decoded and matched by rules that build
on each other:

| Rule ID | Level | Fires when | Meaning |
|---------|-------|-----------|---------|
| `5503` | 5 | PAM reports an authentication failure | a single failed login |
| `5710` | 5 | login attempt for a non-existent user | attacker is guessing usernames too |
| `2502` | 10 | several failures from one source in a short window | **correlated brute-force pattern** |

The important step is the **correlation**: individual failures are low severity (level 5),
but when several happen quickly Wazuh raises a level-10 alert. A SOC analyst triages on that
escalation — it is the difference between "someone mistyped a password" and "this is an
attack".

## MITRE ATT&CK

- `T1110 — Brute Force` / `T1110.001 — Password Guessing` (Credential Access)

## Verifying a detection

```bash
# On the Wazuh server — authoritative alert log:
sudo tail -n 30 /var/ossec/logs/alerts/alerts.log

# In the dashboard:
#   Threat intelligence → Threat Hunting → search: sshd
```

## Hardening (how to stop the attack working)

Key-based SSH auth with `PasswordAuthentication no`, `fail2ban`, MFA, and restricting SSH
exposure. See [INC-001](../incidents/incident-001-ssh-brute-force.md) for the full
recommendation set.
