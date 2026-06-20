#!/usr/bin/env bash
# fetch-policy.sh — récupère la politique de divulgation d'une cible AVANT de tester.
#
# Lit /.well-known/security.txt (RFC 9116) + /security.txt. La présence d'un
# security.txt = il existe (probablement) un programme/contact → LIRE la policy
# et confirmer le scope + les méthodes autorisées avant de pointer le moindre outil.
#
# Usage : fetch-policy.sh <domaine>
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $0 <domaine>" >&2; exit 64; }
d="$1"
found=0
for u in "https://$d/.well-known/security.txt" "https://$d/security.txt"; do
  echo "=== $u ==="
  body=$(curl -fsS -m 12 -A "Mozilla/5.0 (security-research)" "$u" 2>/dev/null || true)
  if [ -n "$body" ]; then
    found=1
    echo "$body" | grep -iE '^(Contact|Policy|Canonical|Encryption|Acknowledgments|Hiring|Expires):' || echo "$body" | head -20
  else
    echo "  (absent ou inaccessible)"
  fi
  echo
done
if [ "$found" -eq 1 ]; then
  echo "→ security.txt présent. LIS la Policy ci-dessus + confirme le scope avant tout test."
else
  echo "→ Pas de security.txt. Vérifie manuellement HackerOne/Bugcrowd/Intigriti/YesWeHack."
  echo "  PAS de programme trouvé = PAS d'autorisation = NE PAS tester."
fi
