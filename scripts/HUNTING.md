# Playbook chasse — du programme au rapport

Flux complet, scope-gardé. Tout est dans `~/tools/scripts/`.

## 0. Avant tout — autorisation
```bash
./fetch-policy.sh cible.com        # lit security.txt → confirme qu'il y a un programme
```
Crée le compte plateforme (YesWeHack/Intigriti/H1/Bugcrowd), 2FA, **lis la policy entière**.

## 1. Définir le scope
```bash
cp scopes/_TEMPLATE.txt scopes/MONPROG.txt
$EDITOR scopes/MONPROG.txt          # remplis : type PAID/VDP, scan auto oui/non, in-scope, !out-of-scope
```
Tant que le scope est vide → tous les scripts **refusent** (sécurité).

## 2. Recon initial (in-scope filtré)
```bash
./recon-scope.sh scopes/MONPROG.txt           # passif : subfinder→httpx→gowitness
./recon-scope.sh scopes/MONPROG.txt --brute   # + bruteforce DNS (si scan DNS autorisé)
./recon-scope.sh scopes/MONPROG.txt --active  # + nuclei (UNIQUEMENT si scan auto autorisé)
```
Sorties → `recon-out/MONPROG/` : `live.txt`, `shots/` (screenshots de triage), `nuclei.txt`.

## 3. Monitoring continu (être premier sur les assets neufs)
```bash
./bb-monitor.sh cible.com                      # diff vs snapshot → notify les nouveaux
# cron 6h :
0 */6 * * * ~/tools/scripts/bb-monitor.sh cible.com >> ~/tools/scripts/monitor-data/cron.log 2>&1
```

## 4. Tester à la main, sans déborder
```bash
./safe-run.sh scopes/MONPROG.txt nuclei -u https://api.cible.com   # refuse si hors-scope
./safe-run.sh scopes/MONPROG.txt x8 -u https://cible.com/api -w params.txt
```

## 5. Bugs à viser en premier (faible skill, bon ROI)
- **Subdomain takeover** : `recon/dnsReaper/.venv/bin/python recon/dnsReaper/main.py file --filename recon-out/MONPROG/live.txt`
- **Secrets JS/git** : `cat js_urls | mantra` · `noseyparker scan <dump> && noseyparker report`
- **Params cachés → IDOR/injection** : `x8 -u https://cible/api -w params.txt`
- **Panels/dashboards exposés, misconfig, info-disclosure** : triage les `shots/`.

## 6. Rapport (qualité = acceptation + €)
Le cerveau = `bb-toolkit` (BDE) :
```bash
cd bb-toolkit && ./bde.sh report score|improve|platform-ready
```

---
**Règle d'or** : pas de programme → pas d'autorisation → on ne lance rien. Le scope.txt EST
le contrat. `safe-run` + le filtre in-scope de `recon-scope` sont les filets ; ils ne remplacent
pas la lecture de la policy.
