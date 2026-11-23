#!/usr/bin/env bash
# Redemarre la VM et met a jour la regle SSH si votre IP publique a change.
# A lancer VOUS-MEME en debut de seance.
set -euo pipefail
RG="${RG:-rg-lab-devsecops-ia}"
VM="${VM:-labsec-vm}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$DIR/maj-ip.sh"
az vm start -g "$RG" -n "$VM"
IP="$(az network public-ip show -g "$RG" -n labsec-pip --query ipAddress -o tsv)"
echo "VM demarree. Connexion : ssh labadmin@$IP"
