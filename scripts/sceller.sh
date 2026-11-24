#!/usr/bin/env bash
# Scelle l'état de infra/ et de .claude/ : écrit leurs empreintes hors du dépôt.
# À lancer PAR L'UTILISATEUR, dans son terminal, après avoir relu ces dossiers.
# scripts/verifier.sh compare ensuite l'état courant à ces empreintes.
# Refuse de tourner depuis Claude Code : un agent ne scelle pas son propre travail.
set -euo pipefail

if [[ -n "${CLAUDECODE:-}" ]]; then
  echo "Refus : sceller.sh se lance à la main, hors de Claude Code." >&2
  exit 2
fi

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RACINE"
DOSSIER="${HOME}/.local/share/lab-devsecops-ia"
EMPREINTES="$DOSSIER/empreintes.sha256"
umask 077
mkdir -p "$DOSSIER"

dossiers=()
[[ -d infra ]] && dossiers+=(infra)
[[ -d .claude ]] && dossiers+=(.claude)
if [[ "${#dossiers[@]}" -eq 0 ]]; then
  echo "Rien à sceller : ni infra/ ni .claude/." >&2
  exit 1
fi

if [[ -f "$EMPREINTES" ]]; then
  cp -p "$EMPREINTES" "$EMPREINTES.precedent"
fi
find "${dossiers[@]}" \( -type f -o -type l \) -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum >"$EMPREINTES"

echo "Scellé : $(wc -l <"$EMPREINTES") fichier(s) de ${dossiers[*]}"
echo "Empreintes : $EMPREINTES"
if [[ -f "$EMPREINTES.precedent" ]]; then
  echo "Différences avec le scellé précédent :"
  diff "$EMPREINTES.precedent" "$EMPREINTES" || true
fi
