#!/usr/bin/env bash
# Met a jour la regle SSH du NSG avec votre IP publique actuelle.
# Utile si votre box internet change d adresse.
set -euo pipefail
RG="${RG:-rg-lab-devsecops-ia}"
NSG="${NSG:-labsec-nsg}"
RULE="Autoriser-SSH-depuis-IP-admin"
MON_IP="${MON_IP_FORCE:-$(curl -fsS -4 https://api.ipify.org || true)}"
[[ "$MON_IP" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || { echo "ERREUR : IP publique introuvable." >&2; exit 1; }
ACTUELLE="$(az network nsg rule show -g "$RG" --nsg-name "$NSG" -n "$RULE" --query sourceAddressPrefix -o tsv)"
if [[ "$ACTUELLE" == "$MON_IP/32" ]]; then
  echo "Regle SSH deja a jour ($MON_IP)."
else
  az network nsg rule update -g "$RG" --nsg-name "$NSG" -n "$RULE" --source-address-prefixes "$MON_IP/32" >/dev/null
  echo "Regle SSH mise a jour : $ACTUELLE -> $MON_IP/32"
fi
