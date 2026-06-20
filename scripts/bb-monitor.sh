#!/usr/bin/env bash
# bb-monitor.sh — monitoring continu d'assets pour bug bounty.
#
# Re-recon un domaine (passif), DIFF vs le dernier snapshot, et sur les NOUVEAUX
# hôtes live : screenshot (gowitness) + notif (notify, si configuré). Être le
# premier sur un asset neuf = là où l'argent du bug bounty se fait.
#
# ⚠️ N'UTILISE QUE DU RECON PASSIF (subfinder) + probing HTTP léger. Ne lance
# AUCUN scan d'exploit. À n'exécuter QUE sur un domaine d'un programme autorisé.
#
# Usage : bb-monitor.sh <domaine> [--brute]
#   --brute : ajoute un bruteforce DNS (puredns) — plus lourd, à n'utiliser que
#             si le programme autorise le scan actif DNS.
#
# Cron (toutes les 6h) :
#   0 */6 * * * ~/tools/scripts/bb-monitor.sh example.com >> ~/tools/scripts/monitor-data/cron.log 2>&1
set -euo pipefail

[ $# -ge 1 ] || { echo "usage: $0 <domaine> [--brute]" >&2; exit 64; }
domain="$1"; brute="${2:-}"
export PATH="$HOME/go/bin:$PATH"

data_dir="$HOME/tools/scripts/monitor-data/$domain"
mkdir -p "$data_dir/shots"
prev="$data_dir/hosts.txt"; curr="$data_dir/hosts.new"; newf="$data_dir/hosts.diff"
ts="$(date -u +%Y%m%dT%H%M%SZ 2>/dev/null || echo snapshot)"

echo "[monitor] $domain @ $ts — recon passif…"

# 1. Sous-domaines (passif) + bruteforce optionnel.
{
  subfinder -d "$domain" -silent 2>/dev/null || true
  if [ "$brute" = "--brute" ] && command -v puredns >/dev/null; then
    wl=/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt
    [ -f "$wl" ] && puredns bruteforce "$wl" "$domain" -r "$HOME/tools/recon/resolvers.txt" -q 2>/dev/null || true
  fi
} | sort -u > "$data_dir/subs.txt"

# 2. Garde uniquement les hôtes live (probing HTTP léger).
httpx -l "$data_dir/subs.txt" -silent 2>/dev/null | sed 's#^https\?://##; s#/.*##' | sort -u > "$curr"

# 3. Diff vs snapshot précédent.
touch "$prev"
comm -13 "$prev" "$curr" > "$newf" || true
new_count=$(wc -l < "$newf" | tr -d ' ')

echo "[monitor] live=$(wc -l < "$curr" | tr -d ' ')  nouveaux=$new_count"

if [ "$new_count" -gt 0 ]; then
  echo "[monitor] NOUVEAUX assets :"; sed 's/^/    + /' "$newf"
  # Screenshots des nouveaux (triage visuel).
  command -v gowitness >/dev/null && gowitness scan file -f "$newf" --screenshot-path "$data_dir/shots" -q 2>/dev/null || true
  # Notif (si notify configuré).
  if command -v notify >/dev/null && [ -f "$HOME/.config/notify/provider-config.yaml" ]; then
    { echo "🆕 $new_count nouveaux assets sur $domain :"; cat "$newf"; } | notify -silent 2>/dev/null || true
  fi
  # Archive le diff horodaté.
  cp "$newf" "$data_dir/new-$ts.txt"
fi

# 4. Le snapshot courant devient la référence.
cp "$curr" "$prev"
echo "[monitor] snapshot mis à jour ($prev)."
