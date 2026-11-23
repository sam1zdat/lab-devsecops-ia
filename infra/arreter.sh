#!/usr/bin/env bash
# Arrete ET desalloue la VM : le calcul n est plus facture (le disque reste facture).
# A lancer VOUS-MEME en fin de seance.
set -euo pipefail
RG="${RG:-rg-lab-devsecops-ia}"
VM="${VM:-labsec-vm}"
az vm deallocate -g "$RG" -n "$VM"
az vm get-instance-view -g "$RG" -n "$VM" \
  --query "instanceView.statuses[?starts_with(code,'PowerState')].displayStatus" -o tsv
