#!/usr/bin/env bash
# Detruit TOUT le groupe de ressources du lab (VM, disque, reseau, IP, budget).
# Irreversible. A lancer VOUS-MEME. Poussez votre travail sur GitHub avant.
set -euo pipefail
RG="${RG:-rg-lab-devsecops-ia}"
echo "Vous allez supprimer definitivement le groupe de ressources : $RG"
az resource list -g "$RG" --query "[].{type:type, nom:name}" -o table || true
read -r -p "Tapez le nom exact du groupe pour confirmer : " CONFIRM
[[ "$CONFIRM" == "$RG" ]] || { echo "Confirmation incorrecte. Rien n a ete supprime."; exit 1; }
az group delete -n "$RG" --yes
if [[ "$(az group exists -n "$RG")" == "false" ]]; then
  echo "Preuve : le groupe $RG n existe plus."
else
  echo "ATTENTION : le groupe existe encore. Verifiez dans le portail." >&2
  exit 1
fi
