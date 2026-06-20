# Blue team + Secure coding — ajouts 2026-06-14

Complément défensif du toolkit offensif (cf. `BUG_BOUNTY_REPOS.md`).

## 📘 Ressources secure coding / hygiène (docs — à lire, pas à exécuter)

- `secure-coding/CheatSheetSeries` — **LA** référence du code sécurisé. Index : `cheatsheets/`.
  Pertinents iD_i2 : `Authentication`, `Session_Management`, `REST_Security`, `CSRF_Prevention`,
  `SQL_Injection_Prevention`, `Cryptographic_Storage`, `Secrets_Management`, `Input_Validation`.
- `secure-coding/ASVS` — Application Security Verification Standard (checklist L1/L2/L3). Dossier `5.0/`.
- `secure-coding/proactive-controls` — top 10 contrôles proactifs côté dev.
- `secure-coding/DevGuide` — OWASP Developer Guide.
- `secure-coding/Top10` — OWASP Top 10 (toutes éditions/langues).

## 🔍 SAST / supply-chain (outils — attrapent le code & deps dangereux)

Python (venv `sast/.venv`) :
- **semgrep** : SAST multi-langage. `sast/.venv/bin/semgrep --config auto <chemin_code>`
- **bandit** : SAST Python (ton backend FastAPI). `sast/.venv/bin/bandit -r <chemin_backend>`
- **detect-secrets** : hygiène secrets / pre-commit. `sast/.venv/bin/detect-secrets scan <repo>`

Binaires :
- **trivy** (`supply-chain/bin/trivy`) : tout-en-un — vulns deps, IaC, secrets, conteneurs.
  `supply-chain/bin/trivy fs <repo>` · `trivy config <dir>` · `trivy image <img>`
- **grype** (`~/go/bin/grype`) : vulns dépendances/images. `grype dir:<repo>`
- **syft** (`~/go/bin/syft`) : génère un SBOM. `syft dir:<repo> -o spdx-json`
- **osv-scanner** (`~/go/bin/osv-scanner`) : vulns deps via base Google OSV.
  `osv-scanner scan -r <repo>`

## 🛡️ Blue team / detection / DFIR

- `blueteam/sigma` : règles de détection génériques (SIEM-agnostique). Dossier `rules/`.
- `blueteam/atomic-red-team` : tests d'attaque MITRE ATT&CK pour valider tes détections. `atomics/`.
- `blueteam/yara-signature-base` : 800+ règles YARA (Neo23x0). Moteur **yara 4.5.2** déjà système.
  `yara -r blueteam/yara-signature-base/yara/<rule>.yar <cible>`
- **velociraptor** (`blueteam/bin/velociraptor`) : DFIR / endpoint forensics (binaire unique).
  `blueteam/bin/velociraptor gui` (console locale) ou `... artifacts collect ...`
- **volatility3** (`blueteam/.venv-vol/bin/vol`) : forensics mémoire.
  `blueteam/.venv-vol/bin/vol -f dump.raw windows.pslist`

## 🎯 Quick wins sur le backend iD_i2 (hygiène code)

```bash
cd ~/tools
# SAST Python sur le backend
sast/.venv/bin/bandit -r /home/urahara/Bureau/id_i2_backend/backend/app
# Règles secure-defaults + OWASP
sast/.venv/bin/semgrep --config "p/python" --config "p/secure-defaults" \
  /home/urahara/Bureau/id_i2_backend/backend
# Vulns dépendances
~/go/bin/osv-scanner scan -r /home/urahara/Bureau/id_i2_backend/backend
# Fuite de secrets dans l'historique
sast/.venv/bin/detect-secrets scan /home/urahara/Bureau/id_i2_backend/backend
```

Note scope : SAST/secrets sur iD_i2 = OK (c'est ton code). blueteam DFIR/detection = usage général.
