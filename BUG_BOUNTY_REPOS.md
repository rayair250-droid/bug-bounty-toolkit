# Bug bounty / web pentest repos

## Recon

- `recon/subfinder`: enumeration passive de sous-domaines.
- `recon/httpx`: probing HTTP, titres, technologies, status codes.
- `recon/katana`: crawler moderne.
- `recon/amass`: cartographie d'assets et sous-domaines.
- `recon/gau`: URLs historiques.
- `recon/waybackurls`: URLs Wayback.
- `recon/gf` + `recon/gf-patterns`: extraction de patterns interessants.
- `recon/hakrawler`: crawler rapide.
- `recon/qsreplace`, `recon/anew`, `recon/unfurl`, `recon/assetfinder`: helpers de pipeline.
- `recon/dnsx`, `recon/naabu`, `recon/tlsx`, `recon/asnmap`, `recon/alterx`: DNS, ports, TLS, ASN et permutations.
- `recon/subjack`, `recon/can-i-take-over-xyz`: subdomain takeover leads.
- `recon/cloud_enum`, `recon/CloudBrute`: enumeration cloud legere.

## Web

- `web/nuclei`: scanner template-based.
- `templates/nuclei-templates`: templates Nuclei officiels.
- `web/ffuf`: fuzzing web.
- `web/sqlmap`: tests SQLi autorises.
- `web/dalfox`: XSS scanner.
- `web/XSStrike`: analyse XSS.
- `web/kiterunner`: discovery d'API.
- `web/interactsh`: OAST/OOB testing.
- `web/zaproxy`: proxy/scanner web.
- `web/crlfuzz`, `web/jsluice`, `web/subjs`: CRLF et analyse JavaScript.
- `web/feroxbuster`: content discovery recursive.
- `web/commonspeak2-wordlists`, `web/assetnote-wordlists`, `web/fuzzing-templates`: wordlists/templates pour API et fuzzing.
- `web/Corsy`: CORS scanner, garde en brut; le toolkit utilise aussi son propre checker strict.
- `web/GraphQLmap`, `web/clairvoyance`: GraphQL manuel/schema discovery.

## Code / secrets

- `secrets/trufflehog`: verification de secrets exposes.
- `secrets/gitleaks`: detection de secrets dans repos et dossiers.
- `code/Arjun`: discovery de parametres caches si installe.

## Burp

- `burp/autorize`: controles d'autorisation.
- `burp/param-miner`: hidden params/headers/cookies.
- `burp/LoggerPlusPlus`: journalisation Burp.
- `burp/hackvertor`: transformations/encodages.
- `burp/turbo-intruder`: attaques controlees a haute complexite.
- `burp/websocket-turbo-intruder`: fuzz WebSocket.
- `burp/BChecks`: checks Burp declaratifs.
- `burp/bambdas`: filtres/scripts Burp.

## Wordlists / payloads

- `wordlists/PayloadsAllTheThings`: payloads et methodos.
- `wordlists/SecLists-system`: lien vers le paquet Parrot `/usr/share/seclists`.

## Learning

- `learning/wstg`: OWASP Web Security Testing Guide.
- `learning/API-Security`: OWASP API Security.

## Local toolkit

- `scripts/bb-toolkit`: scripts recon/scan, installateur Go, update des repos.

## Ajouts 2026-06-14 (gaps comblés) — commandes de lancement

Outils Go (dans `~/go/bin`, déjà dans le PATH → appel direct par nom) :

- `kxss`: repère les paramètres reflétés (XSS pipeline). `cat urls.txt | kxss`
- `Gxss`: check de réflexion de params. `cat urls.txt | Gxss -c 100`
- `gospider`: crawler rapide. `gospider -s https://cible -d 2`
- `notify`: notifications pipeline (Slack/Discord/Telegram). `... | notify`
- `mantra`: secrets/clés dans les fichiers JS. `cat js_urls.txt | mantra`

Outils Python (venv dédié → lancer via le chemin du venv) :

- `web/jwt_tool`: test JWT (alg:none, brute secret, forge claims).
  `web/jwt_tool/.venv/bin/python web/jwt_tool/jwt_tool.py <JWT>`
- `web/SecretFinder`: secrets dans JS (regex).
  `web/SecretFinder/.venv/bin/python web/SecretFinder/SecretFinder.py -i https://cible/app.js -o cli`
- `web/graphw00f`: fingerprint moteur GraphQL.
  `web/graphw00f/.venv/bin/python web/graphw00f/main.py -d -f -t https://cible/graphql`
- `web/uro`: dédup/nettoyage d'URLs. `cat urls.txt | web/uro-venv/bin/uro`
- `recon/dnsReaper`: subdomain takeover moderne (~50 signatures).
  `recon/dnsReaper/.venv/bin/python recon/dnsReaper/main.py file --filename subs.txt`
- `osint/theHarvester`: OSINT emails/sous-domaines/hosts.
  `osint/theHarvester/.venv/bin/theHarvester -d cible.com -b all`
- `osint/GitDorker`: dorking GitHub (nécessite token GH dans .env).
  `osint/GitDorker/.venv/bin/python osint/GitDorker/GitDorker.py -tf TOKENS -q cible.com -d dorks`
- `cloud/ScoutSuite`: audit posture cloud (aws/gcp/azure/k8s).
  `cloud/ScoutSuite/.venv/bin/scout aws`
- `cloud/prowler`: audit conformité cloud (v3.11). `cloud/prowler/.venv/bin/prowler aws`
- `mobile/`: frida + objection (instrumentation mobile).
  `mobile/.venv/bin/objection -g <pkg> explore`

Orchestrateur :

- `recon/reconftw`: enchaîne tout le pipeline recon. `recon/reconftw/reconftw.sh -d cible.com -r`
  NOTE: `install.sh` NON lancé (re-télécharge ~60 outils déjà présents). Il s'appuie sur les
  binaires du PATH ; lancer `install.sh` une fois si des outils manquent, sinon configurer
  `reconftw.cfg` pour pointer sur les binaires existants.

Note scope: cloud/ + mobile/ sont des compléments hors périmètre web app. Présents pour usage
bug bounty général uniquement, sur cibles autorisées.

## Ajouts 2026-06-20 (gaps comblés)

- `gowitness` (~/go/bin) : screenshots HTTP à l'échelle = triage visuel rapide (chromium présent). `gowitness scan file -f hosts.txt`
- `uncover` (~/go/bin) : recon via moteurs (Shodan/Censys/Fofa/Quake) — clés API dans `~/.config/uncover/`. `uncover -q 'ssl:"cible.com"'`
- `cdncheck` (~/go/bin) : détecte IP derrière CDN/WAF (évite de fuzzer un edge cache). `cat ips.txt | cdncheck`
- `puredns` + `shuffledns` + `massdns` (~/go/bin) : résolution + bruteforce DNS massif. Resolvers `~/tools/recon/resolvers.txt` (16k trickest), wordlist `/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt`. `puredns bruteforce wl.txt cible.com -r ~/tools/recon/resolvers.txt`
- `web/smuggler` : HTTP request smuggling. `python3 web/smuggler/smuggler.py -u https://cible`

**Le cerveau = `scripts/bb-toolkit` (BDE)** : policy/scope engine, sélection de programmes + ROI,
hypothèses, evidence studio, scoring rapport, hunt mode. Les outils ci-dessus = *atomes* ; toute
chasse passe par le scope de BDE (`./bde.sh policy check --asset --action`) pour rester in-scope.

**À configurer (clés API gratuites) pour exploiter à fond** : `~/.config/subfinder/provider-config.yaml`
(Shodan/Censys/VirusTotal/SecurityTrails…) + `~/.config/uncover/`. Sans clés, recon passif limité.

### Ajouts 2026-06-20 (2e vague) — outils modernes
- `x8` (~/go/bin) : découverte de **params cachés** (Rust, rapide, > Arjun). `x8 -u https://cible/api -w params.txt`
- `web/waymore-venv/bin/waymore` : harvesting d'URLs **multi-sources** + télécharge les réponses. `waymore -i cible.com -mode U`
- `noseyparker` (~/go/bin) : scan de **secrets** ultra-rapide. `noseyparker scan ./dump && noseyparker report`
- `mobile/apkleaks-venv/bin/apkleaks` : secrets/endpoints dans un **APK**. `apkleaks -f app.apk`
- `cent` (~/go/bin) : agrège les **templates nuclei communautaires**. `cent init && cent` → templates dans `~/.cent/`

### Scripts maison (2026-06-20) — `~/tools/scripts/`
- **`safe-run.sh <scope-file> <commande...>`** : garde-fou de scope. Refuse la commande si un host visé n'est pas in-scope (wildcards `*.dom` + hors-scope `!dom`). Filet anti-accident, à préfixer devant les outils actifs. Testé OK.
- **`bb-monitor.sh <domaine> [--brute]`** : monitoring continu = subfinder(+puredns)→httpx→**diff vs snapshot**→gowitness+notify sur les NOUVEAUX assets. Recon passif only. Cron : `0 */6 * * * ~/tools/scripts/bb-monitor.sh cible.com`. Données dans `scripts/monitor-data/<domaine>/`.
- **`fetch-policy.sh <domaine>`** : récupère `security.txt` (RFC 9116) → lire l'autorisation/scope AVANT de tester.
- **`notify`** : config scaffold `~/.config/notify/provider-config.yaml` (Telegram/Discord, à remplir le token).

**Hygiène** : `gitleaks` self-scan de `scripts/bb-toolkit` = 4 hits, **tous faux positifs** (placeholders `ATTACKER_TOKEN`/`YOUR_TOKEN` + exemple de payload `BEGIN PRIVATE KEY` dans `integrations/shuvonsec/imported/` docs). Aucun secret réel committé.
