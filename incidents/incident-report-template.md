# Incident Report — <krótki tytuł, np. "SSH Brute Force na hoście Linux">

- **ID:** INC-001
- **Data / czas wykrycia:** YYYY-MM-DD HH:MM
- **Analityk:** <Twoje imię>
- **Poziom (severity):** Low / Medium / High / Critical
- **Status:** Open / Contained / Closed

## 1. Podsumowanie (1–3 zdania)
Co się stało, na którym hoście, i jaki był skutek — w skrócie, dla kogoś, kto ma 10 sekund.

## 2. Wykrycie
- **Źródło alertu:** (np. reguła Wazuh nr X, log `auth.log`, Sysmon Event ID Y)
- **Co podniosło alert:** (jaki warunek / wzorzec)
- **Znacznik czasu pierwszego zdarzenia:**

## 3. Analiza (co pokazują dowody)
Chronologia zdarzeń oparta na logach. Wklej **konkretne linie logów** / zrzuty, i
wyjaśnij, co każda oznacza. Odpowiedz na: kto, skąd (IP), kiedy, jak, czy się udało.

```
<tu wklej surowe logi / dowody>
```

## 4. Ocena skutku (impact)
Czy atak się powiódł? Co napastnik mógł osiągnąć? Jakie dane/systemy były zagrożone?

## 5. Reakcja (response)
Co zrobiono (albo co należałoby zrobić): blokada IP, reset haseł, izolacja hosta itd.

## 6. Rekomendacje (żeby się nie powtórzyło)
Konkretne kroki zapobiegawcze: (np. fail2ban, klucze SSH zamiast haseł, MFA, hardening).

## 7. Mapowanie MITRE ATT&CK (opcjonalnie, robi dobre wrażenie)
- Taktyka / Technika: (np. `T1110 — Brute Force`)
