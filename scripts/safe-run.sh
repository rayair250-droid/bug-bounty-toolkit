#!/usr/bin/env bash
# safe-run.sh — garde-fou de scope (anti-accident, défense en profondeur).
#
# Refuse d'exécuter une commande si un des hôtes ciblés n'est PAS in-scope.
# Best-effort : scanne TOUS les arguments à la recherche de tokens host/URL et
# les valide contre un fichier de scope. Ce n'est PAS un sandbox réseau — c'est
# un filet pour éviter le coup classique "j'ai collé le mauvais domaine".
#
# Usage : safe-run.sh <scope-file> <commande...>
#   ex : safe-run.sh scope.txt nuclei -u https://api.example.com
#
# Format scope-file (un par ligne ; '#' = commentaire) :
#   example.com            # host exact
#   *.example.com          # wildcard (matche n'importe quel sous-domaine)
#   !internal.example.com  # '!' = HORS scope explicite (prioritaire)
#
# Règle : un host est AUTORISÉ s'il matche une entrée in-scope ET aucune entrée '!'.
set -euo pipefail

[ $# -ge 2 ] || { echo "usage: $0 <scope-file> <commande...>" >&2; exit 64; }
scope="$1"; shift
[ -f "$scope" ] || { echo "[safe-run] scope-file introuvable: $scope" >&2; exit 66; }

# Charge les entrées in-scope et out-of-scope.
mapfile -t in_scope  < <(grep -vE '^\s*(#|!|$)' "$scope" | sed 's/#.*//' | tr -d '[:blank:]')
mapfile -t out_scope < <(grep -E '^\s*!' "$scope" | sed 's/^[[:space:]]*!//; s/#.*//' | tr -d '[:blank:]')

host_in_list() {  # $1=host  $2...=patterns
  local host="$1"; shift
  local p
  for p in "$@"; do
    [ -z "$p" ] && continue
    if [[ "$p" == \*.* ]]; then            # wildcard *.dom → suffixe .dom (ou égal à dom)
      local base="${p#\*.}"
      [[ "$host" == "$base" || "$host" == *".$base" ]] && return 0
    else
      [[ "$host" == "$p" ]] && return 0
    fi
  done
  return 1
}

# Extrait les tokens ressemblant à un host depuis les args (URLs + domaines nus).
hosts=()
for arg in "$@"; do
  for tok in $(grep -oE '([a-zA-Z]+://)?[a-zA-Z0-9._-]+\.[a-zA-Z]{2,}' <<<"$arg" || true); do
    h="${tok#*://}"; h="${h%%/*}"; h="${h%%:*}"   # vire scheme, path, port
    hosts+=("$h")
  done
done

# Dédup.
mapfile -t hosts < <(printf '%s\n' "${hosts[@]}" | sort -u | grep -v '^$' || true)

if [ ${#hosts[@]} -eq 0 ]; then
  echo "[safe-run] AUCUN host détecté dans la commande — refus (sécurité)." >&2
  echo "[safe-run] passe la cible explicitement, ou lance l'outil sans safe-run si pas de cible réseau." >&2
  exit 1
fi

for h in "${hosts[@]}"; do
  if host_in_list "$h" "${out_scope[@]:-}"; then
    echo "[safe-run] ⛔ $h est HORS-SCOPE (entrée '!') → REFUS." >&2; exit 1
  fi
  if ! host_in_list "$h" "${in_scope[@]:-}"; then
    echo "[safe-run] ⛔ $h n'est PAS in-scope ($scope) → REFUS." >&2; exit 1
  fi
done

echo "[safe-run] ✅ in-scope: ${hosts[*]} — exécution." >&2
exec "$@"
