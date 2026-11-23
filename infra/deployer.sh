#!/usr/bin/env bash
# Deploie la VM du lab dans un groupe de ressources dedie.
# A lancer VOUS-MEME, sur votre PC, avec Azure CLI connecte (az login).
# Etapes : verifications -> apercu des changements (what-if) -> confirmation -> deploiement.
set -euo pipefail

RG="${RG:-rg-lab-devsecops-ia}"
LOCATION="${LOCATION:-francecentral}"
SSH_PUB="${SSH_PUB:-$HOME/.ssh/id_ed25519.pub}"
EMAIL="${EMAIL:-}"
BUDGET="${BUDGET:-30}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echec() { echo "ERREUR : $*" >&2; exit 1; }
demander() { local r; read -r -p "$1 [o/N] " r; [[ "$r" =~ ^[oOyY]$ ]]; }

command -v az >/dev/null || echec "Azure CLI introuvable. Installez-la puis lancez 'az login'."
command -v curl >/dev/null || echec "curl introuvable."
az account show >/dev/null 2>&1 || echec "Pas connecte. Lancez 'az login'."
[[ -f "$SSH_PUB" ]] || echec "Cle publique SSH introuvable : $SSH_PUB (ssh-keygen -t ed25519)."
[[ -n "$EMAIL" ]] || echec "Indiquez votre e-mail : EMAIL=vous@exemple.fr bash infra/deployer.sh"

SUB_NAME="$(az account show --query name -o tsv)"
SUB_ID="$(az account show --query id -o tsv)"
echo "Abonnement actif : $SUB_NAME ($SUB_ID)"
demander "Est-ce bien votre abonnement PERSONNEL ?" || echec "Arret. Choisissez le bon abonnement : az account set -s <id>."

MON_IP="${MON_IP_FORCE:-$(curl -fsS -4 https://api.ipify.org || true)}"
[[ "$MON_IP" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || echec "Impossible de determiner votre IP publique. Relancez avec MON_IP_FORCE=x.x.x.x."
echo "Votre IP publique : $MON_IP (seule source autorisee en SSH)"
demander "Utiliser cette IP ?" || echec "Arret. Relancez avec MON_IP_FORCE=x.x.x.x."

# Image Ubuntu : 24.04 si disponible dans la region, sinon 22.04 (Gen2).
OFFER="ubuntu-24_04-lts"; SKU="server"
if [[ -z "$(az vm image list --location "$LOCATION" --publisher Canonical --offer "$OFFER" --sku "$SKU" --all --query '[0].urn' -o tsv 2>/dev/null)" ]]; then
  echo "Ubuntu 24.04 introuvable dans $LOCATION : bascule sur Ubuntu 22.04 Gen2."
  OFFER="0001-com-ubuntu-server-jammy"; SKU="22_04-lts-gen2"
fi
echo "Image : Canonical:$OFFER:$SKU:latest"

# Le budget n est cree qu une fois (sa date de debut ne doit pas changer ensuite).
DEPLOY_BUDGET=true
if az group exists -n "$RG" | grep -q true; then
  if az consumption budget show --budget-name labsec-budget --resource-group "$RG" >/dev/null 2>&1; then
    DEPLOY_BUDGET=false
  fi
fi

PARAMS=(
  location="$LOCATION"
  sshPublicKey="$(cat "$SSH_PUB")"
  allowedSshSourceIp="$MON_IP"
  notificationEmail="$EMAIL"
  monthlyBudget="$BUDGET"
  imageOffer="$OFFER"
  imageSku="$SKU"
  deployBudget="$DEPLOY_BUDGET"
)

echo
echo "Cout indicatif : VM D4as_v5 environ 0,11 a 0,36 \$/h selon la region, plus le disque (~10 \$/mois)."
echo "Arret automatique chaque soir a 21h00. Alerte de budget : $BUDGET (devise de l abonnement)."
demander "Creer ou mettre a jour le groupe de ressources $RG dans $LOCATION ?" || echec "Arret demande."
az group create -n "$RG" -l "$LOCATION" --tags projet=lab-devsecops-ia >/dev/null

echo "Apercu des changements (what-if) :"
az deployment group what-if -g "$RG" -f "$DIR/main.bicep" -p "${PARAMS[@]}"
demander "Appliquer ces changements (depense reelle) ?" || echec "Arret demande. Rien n a ete deploye."

az deployment group create -g "$RG" -n "lab-$(date +%Y%m%d-%H%M)" -f "$DIR/main.bicep" -p "${PARAMS[@]}" \
  --query "properties.outputs" -o json

echo
echo "VM creee. Attendez 5 a 10 minutes la fin de la preparation (cloud-init)."
echo "Puis : ssh labadmin@<ipPublique>  et  cloud-init status --wait"
