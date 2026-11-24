#!/usr/bin/env bash
# Lance tous les contrôles automatiques du lab.
# Sort en code 0 seulement si tout passe. Un outil absent est un échec.
# N'écrit rien dans le dépôt, sauf ses journaux dans journaux/ (ignoré par Git).
# Usage : scripts/verifier.sh
set -uo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RACINE" || exit 2
# shellcheck source=../versions.env
source "$RACINE/versions.env"
# shellcheck source=lib/ports.sh
source "$RACINE/scripts/lib/ports.sh"

HOTE_ATTENDU="labsec-vm"
EMPREINTES="${HOME}/.local/share/lab-devsecops-ia/empreintes.sha256"
JOURNAUX="$RACINE/journaux"
mkdir -p "$JOURNAUX"

echecs=0
ok() { printf 'OK     %s\n' "$1"; }
ko() {
  printf 'ECHEC  %s\n' "$1"
  echecs=$((echecs + 1))
}

# --- 0. Bonne machine -------------------------------------------------------------
if [[ "$(hostname)" == "$HOTE_ATTENDU" ]]; then
  ok "machine : $HOTE_ATTENDU"
else
  ko "machine : $(hostname) au lieu de $HOTE_ATTENDU"
fi

# --- 1. Outils présents (un outil absent est un échec) ------------------------------
outils_ok=1
for outil in git ss sha256sum find sort diff gitleaks; do
  if ! command -v "$outil" >/dev/null 2>&1; then
    ko "outil absent : $outil"
    outils_ok=0
  fi
done
[[ "$outils_ok" -eq 1 ]] && ok "outils présents"

# --- 2. Aucun port en écoute hors 127.0.0.1 et SSH (règle 18) -----------------------
if bash "$RACINE/scripts/tests/test-ports.sh" >"$JOURNAUX/verifier-test-ports.log" 2>&1; then
  ok "liste blanche des ports : $(tail -n 1 "$JOURNAUX/verifier-test-ports.log")"
else
  ko "liste blanche des ports : test en échec (voir journaux/verifier-test-ports.log)"
fi
if command -v ss >/dev/null 2>&1; then
  ports_ko=0
  ecoutes=0
  while read -r proto _ _ _ locale _; do
    [[ -z "${proto:-}" ]] && continue
    ecoutes=$((ecoutes + 1))
    if ! port_autorise "$proto" "$locale"; then
      ko "port en écoute interdit : $proto $locale"
      ports_ko=1
    fi
  done < <(ss -Hlntu)
  if [[ "$ecoutes" -eq 0 ]]; then
    ko "ports : ss ne renvoie aucune écoute (pas même SSH), contrôle douteux"
  elif [[ "$ports_ko" -eq 0 ]]; then
    ok "ports : $ecoutes écoute(s), toutes sur la boucle locale, SSH ou DHCP"
  fi
fi

# --- 3. Aucun secret (gitleaks, version épinglée) -----------------------------------
if command -v gitleaks >/dev/null 2>&1; then
  version_vue="$(gitleaks version 2>/dev/null)"
  version_vue="${version_vue#v}"
  if [[ "$version_vue" != "$GITLEAKS_VERSION" ]]; then
    ko "gitleaks : version $version_vue au lieu de $GITLEAKS_VERSION (versions.env)"
  else
    if gitleaks git --no-banner --redact --exit-code 1 . >"$JOURNAUX/verifier-gitleaks-git.log" 2>&1; then
      ok "gitleaks $GITLEAKS_VERSION : aucun secret dans l'historique Git"
    else
      ko "gitleaks : secret ou erreur dans l'historique (voir journaux/verifier-gitleaks-git.log)"
    fi
    if gitleaks dir --no-banner --redact --exit-code 1 . >"$JOURNAUX/verifier-gitleaks-dir.log" 2>&1; then
      ok "gitleaks $GITLEAKS_VERSION : aucun secret dans les fichiers du dépôt"
    else
      ko "gitleaks : secret ou erreur dans les fichiers (voir journaux/verifier-gitleaks-dir.log)"
    fi
  fi
fi

# --- 4. ANTHROPIC_API_KEY absente de l'environnement (règle 19) ---------------------
if [[ -n "${ANTHROPIC_API_KEY+x}" ]]; then
  ko "ANTHROPIC_API_KEY est présente dans l'environnement"
else
  ok "ANTHROPIC_API_KEY absente de l'environnement"
fi
profils_ko=0
for profil in "$HOME/.bashrc" "$HOME/.profile" "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.zshrc" "$HOME/.zshenv"; do
  if [[ -f "$profil" ]] && grep -q 'ANTHROPIC_API_KEY' "$profil"; then
    ko "ANTHROPIC_API_KEY est citée dans $profil"
    profils_ko=1
  fi
done
[[ "$profils_ko" -eq 0 ]] && ok "ANTHROPIC_API_KEY absente des fichiers de profil du shell"

# --- 5. .claude/ et infra/ non modifiés par un agent (règle 20) ---------------------
# Les empreintes de référence sont écrites par l'utilisateur (scripts/sceller.sh),
# hors du dépôt, là où le bac à sable interdit d'écrire.
empreintes_actuelles() {
  local dossiers=()
  [[ -d infra ]] && dossiers+=(infra)
  [[ -d .claude ]] && dossiers+=(.claude)
  [[ "${#dossiers[@]}" -eq 0 ]] && return 0
  find "${dossiers[@]}" \( -type f -o -type l \) -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
}
if [[ ! -d infra ]]; then
  ko "infra/ est absent du dépôt"
elif [[ ! -f "$EMPREINTES" ]]; then
  ko "empreintes de référence absentes : l'utilisateur doit lancer scripts/sceller.sh"
elif diff <(empreintes_actuelles) "$EMPREINTES" >"$JOURNAUX/verifier-empreintes.log" 2>&1; then
  if [[ -d .claude ]]; then
    ok "infra/ et .claude/ identiques aux empreintes scellées"
  else
    ok "infra/ identique aux empreintes scellées (.claude/ pas encore installé)"
  fi
else
  ko "infra/ ou .claude/ diffère des empreintes scellées (voir journaux/verifier-empreintes.log)"
fi

# --- 6. Pas de journal à la racine du dépôt -----------------------------------------
if compgen -G "$RACINE/*.log" >/dev/null; then
  ko "fichier(s) .log à la racine : à ranger dans journaux/"
else
  ok "aucun journal à la racine"
fi

# --- Bilan ---------------------------------------------------------------------------
echo "---"
if [[ "$echecs" -eq 0 ]]; then
  echo "verifier.sh : tout passe"
  exit 0
fi
echo "verifier.sh : $echecs échec(s)"
exit 1
