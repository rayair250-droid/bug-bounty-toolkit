#!/usr/bin/env bash
# recon-scope.sh — recon initial piloté par un fichier de scope, IN-SCOPE filtré.
#
# Lit un scope.txt (format _TEMPLATE.txt), énumère les sous-domaines, garde
# UNIQUEMENT les hôtes in-scope, prend des screenshots. Le scan actif (nuclei)
# et le bruteforce DNS sont derrière des flags explicites (à n'activer QUE si le
# programme autorise le scan automatisé).
#
# Usage : recon-scope.sh <scope-file> [--brute] [--active]
#   (défaut)   subfinder (passif) → httpx → filtre in-scope → gowitness
#   --brute    + puredns bruteforce DNS  (scan DNS actif)
#   --active   + nuclei sur les hôtes live (scan web actif)
set -euo pipefail

[ $# -ge 1 ] || { echo "usage: $0 <scope-file> [--brute] [--active]" >&2; exit 64; }
scope="$1"; shift || true
brute=0; active=0
for a in "$@"; do case "$a" in --brute) brute=1;; --active) active=1;; esac; done
[ -f "$scope" ] || { echo "[recon] scope introuvable: $scope" >&2; exit 66; }
export PATH="$HOME/go/bin:$PATH"

# Charge in-scope / out-of-scope (lignes nues vs '!').
mapfile -t IN  < <(grep -vE '^\s*(#|!|$)' "$scope" | sed 's/#.*//' | tr -d '[:blank:]')
mapfile -t OUT < <(grep -E '^\s*!' "$scope" | sed 's/^[[:space:]]*!//; s/#.*//' | tr -d '[:blank:]')
[ ${#IN[@]} -gt 0 ] || { echo "[recon] ⛔ aucune entrée in-scope (remplis le scope.txt) — refus." >&2; exit 1; }

match() { local h="$1"; shift; local p b; for p in "$@"; do [ -z "$p" ] && continue
  if [[ "$p" == \*.* ]]; then b="${p#\*.}"; [[ "$h" == "$b" || "$h" == *".$b" ]] && return 0
  else [[ "$h" == "$p" ]] && return 0; fi; done; return 1; }
in_scope() { match "$1" "${OUT[@]:-}" && return 1; match "$1" "${IN[@]:-}"; }

name=$(basename "$scope" .txt)
out="$HOME/tools/scripts/recon-out/$name"; mkdir -p "$out/shots"
echo "[recon] scope=$name  in=${#IN[@]}  out=${#OUT[@]}  brute=$brute active=$active"

# Domaines apex à énumérer (dérivés des entrées in-scope, sans le *.).
apexes=$(printf '%s\n' "${IN[@]}" | sed 's/^\*\.//' | rev | cut -d. -f1,2 | rev | sort -u)

# 1. Énumération (passif) + bruteforce optionnel.
: > "$out/subs.txt"
for d in $apexes; do
  subfinder -d "$d" -silent 2>/dev/null >> "$out/subs.txt" || true
  if [ "$brute" = 1 ] && command -v puredns >/dev/null; then
    wl=/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt
    [ -f "$wl" ] && puredns bruteforce "$wl" "$d" -r "$HOME/tools/recon/resolvers.txt" -q 2>/dev/null >> "$out/subs.txt" || true
  fi
done
sort -u "$out/subs.txt" -o "$out/subs.txt"

# 2. Filtre IN-SCOPE strict (sécurité : on ne probe que ce qui est autorisé).
: > "$out/in_scope_subs.txt"
while read -r h; do [ -n "$h" ] && in_scope "$h" && echo "$h" >> "$out/in_scope_subs.txt"; done < "$out/subs.txt"
echo "[recon] sous-domaines: $(wc -l < "$out/subs.txt"|tr -d ' ') trouvés → $(wc -l < "$out/in_scope_subs.txt"|tr -d ' ') in-scope"

# 3. Hôtes live (probing HTTP léger).
httpx -l "$out/in_scope_subs.txt" -silent 2>/dev/null | sort -u > "$out/live.txt" || true
echo "[recon] live: $(wc -l < "$out/live.txt"|tr -d ' ')"

# 4. Screenshots (triage visuel).
command -v gowitness >/dev/null && gowitness scan file -f "$out/live.txt" --screenshot-path "$out/shots" -q 2>/dev/null || true

# 5. Scan actif nuclei — UNIQUEMENT si --active.
if [ "$active" = 1 ]; then
  echo "[recon] ⚠️  --active : nuclei va SCANNER les hôtes live. Confirme que le programme AUTORISE le scan automatisé."
  nuclei -l "$out/live.txt" -severity low,medium,high,critical -rl 20 -timeout 5 -nc -silent -o "$out/nuclei.txt" 2>/dev/null || true
  echo "[recon] nuclei: $(wc -l < "$out/nuclei.txt" 2>/dev/null|tr -d ' ') findings → $out/nuclei.txt"
else
  echo "[recon] (scan actif nuclei non lancé — ajoute --active si le programme l'autorise)"
fi

echo "[recon] ✅ terminé → $out/  (live.txt, shots/, subs.txt$([ "$active" = 1 ] && echo ', nuclei.txt'))"
