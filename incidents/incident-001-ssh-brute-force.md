# Incident Report — SSH Brute Force na hoście Linux (wazuh-server)

- **ID:** INC-001
- **Data / czas wykrycia:** 2026-08-14 17:03 UTC
- **Analityk:** Jan Puławski
- **Poziom (severity):** Medium
- **Status:** Closed (symulacja w labie)

## 1. Podsumowanie

14 sierpnia 2026 na hoście `wazuh-server` wykryto serię nieudanych logowań SSH na
nieistniejące konto `hacker`, pochodzących z jednego adresu źródłowego. Wazuh
sklasyfikował tę aktywność jako próbę brute-force (zgadywania hasła). Atak był nieudany —
konto nie istnieje, więc dostępu nie uzyskano. Była to symulacja w labie: błędne hasła
wpisywano ręcznie, bez narzędzi automatyzujących.

## 2. Wykrycie

- **Źródło alertu:** Wazuh (manager, agent 000) — logi SSH z `journald` hosta wazuh-server
- **Reguły, które podniosły alert:**
  - `5503` (level 5) — *PAM: User login failed*
  - `5710` (level 5) — *sshd: Attempt to login using a non-existent user*
  - `2502` (level 10) — *syslog: User missed the password more than one time* (korelacja = wzorzec brute-force)
- **Znacznik czasu pierwszego zdarzenia:** 2026-08-14 17:03:55 UTC
- **Widoczność:** Wazuh dashboard → Threat Hunting (36 zdarzeń „authentication failure")

## 3. Analiza (co pokazują dowody)

Surowe zdarzenia z `/var/ossec/logs/alerts/alerts.log`:

```
Rule: 5503 (level 5) -> 'PAM: User login failed.'
Src IP: 10.0.2.2
Aug 14 17:03:55 wazuh-server sshd-session[4702]: pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=10.0.2.2

Rule: 5710 (level 5) -> 'sshd: Attempt to login using a non-existent user'
Src IP: 10.0.2.2
Aug 14 17:03:57 wazuh-server sshd-session[4702]: Failed password for invalid user hacker from 10.0.2.2 port 49796 ssh2

Rule: 2502 (level 10) -> 'syslog: User missed the password more than one time'
Aug 14 17:04:07 wazuh-server sshd-session[4702]: PAM 2 more authentication failures; logname= uid=0 euid=0 tty=ssh ruser= rhost=10.0.2.2
```

Chronologia:

1. **17:03:55** — pierwsza nieudana próba uwierzytelnienia (PAM, rule 5503). Adres
   źródłowy `10.0.2.2` to brama NAT VirtualBox, czyli host fizyczny (Mac) występujący
   w symulacji jako napastnik.
2. **17:03:57** — próba logowania na **nieistniejące** konto `hacker` (rule 5710). `sshd`
   odnotował „Failed password for invalid user", co wskazuje, że napastnik zgaduje
   zarówno login, jak i hasło.
3. **17:04:07** — po kolejnych porażkach Wazuh **skorelował** wiele zdarzeń w regułę
   `2502` (level 10). Przejście z pojedynczych porażek (level 5) do rozpoznanego
   **wzorca brute-force** (level 10) jest tu kluczowe: system sam podniósł wagę zdarzenia,
   bo rozpoznał *próbę ataku*, a nie pojedynczą pomyłkę.

Powtarzające się porażki z jednego adresu w krótkim czasie i nieistniejący login pasują do
wzorca zgadywania haseł. W tej symulacji próby wykonano **ręcznie** (`ssh` i kilka błędnych
haseł z rzędu), więc skala i tempo są dużo mniejsze niż w ataku prowadzonym narzędziem.

## 4. Ocena skutku (impact)

Atak **nie powiódł się**. Konto `hacker` nie istnieje na hoście, więc żadna próba nie
mogła zakończyć się zalogowaniem — w logach nie ma zdarzenia „Accepted password". Nie
doszło do kompromitacji ani dostępu do danych.

Ryzyko pozostaje realne w scenariuszu, w którym napastnik celowałby w **istniejące**
konto ze słabym lub domyślnym hasłem, albo prowadził długotrwały atak słownikowy — stąd
rekomendacje w sekcji 6.

## 5. Reakcja (response)

W środowisku labowym (atak symulowany, host własny) nie podejmowano działań blokujących.
W realnym incydencie właściwa reakcja obejmowałaby:

- **Zablokowanie źródłowego IP** na firewallu / w fail2ban.
- **Przegląd logów** pod kątem innych prób z tego samego adresu oraz ewentualnych udanych
  logowań (potwierdzenie, że nic się nie powiodło).
- **Weryfikację kont**, które mogły być celem, i wymuszenie zmiany haseł, jeśli zasadne.

## 6. Rekomendacje (żeby się nie powtórzyło)

- **Logowanie kluczami SSH** zamiast haseł i **wyłączenie `PasswordAuthentication`** —
  eliminuje skuteczność brute-force.
- **fail2ban** — automatyczna blokada IP po N nieudanych próbach.
- **MFA** dla dostępu SSH tam, gdzie to możliwe.
- **Ograniczenie dostępu SSH** do znanych adresów (allowlist) / zmiana domyślnego portu.
- **Monitoring** reguły 2502 (level ≥10) jako wczesnego sygnału ataku brute-force.

## 7. Mapowanie MITRE ATT&CK

- **Taktyka:** Credential Access (TA0006)
- **Technika:** `T1110 — Brute Force`, podtechnika `T1110.001 — Password Guessing`

## 8. Dowód wizualny

> 📸 Screenshot z Wazuh dashboard (Threat Hunting — „authentication failure" + mapowanie
> MITRE: Password Guessing / SSH / Brute Force) do dodania w `docs/img/`.
