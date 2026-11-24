# AI-BOM du lab (format simple)

L'inventaire de tout ce qui compose le lab : outils, modèles, agents, serveurs MCP,
cibles. Format simple jusqu'au lot 2. Passage à CycloneDX au lot 3.

Règle 16 : rien n'entre dans le lab sans une ligne ici, avec sa source officielle et
sa version exacte.

Mise à jour : 24 novembre 2026.

## Outils

| Nom | Version exacte | Source officielle | Empreinte | Installé où | Depuis |
|---|---|---|---|---|---|
| gitleaks | 8.30.1 | `github.com/gitleaks/gitleaks` (release `v8.30.1`, `linux_x64`) | SHA-256 de l'archive : `551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb` (vérifiée) | `~/.local/bin/gitleaks` | lot 1 |
| Claude Code | 2.1.325 | Anthropic (installé par l'utilisateur) | — | `/usr/bin/claude` | lot 0 |
| Docker Engine | 29.10.0 | dépôt officiel Docker (`infra/cloud-init.yaml`) | — | système | lot 0 |
| uv | 0.13.9 | `astral.sh/uv` (`infra/cloud-init.yaml`) | — | `~/.local/bin/uv` | lot 0 |
| bubblewrap | 0.9.0 | paquet Ubuntu 24.04 | — | système | lot 0 |

À régler au lot 2 : Docker, uv et Claude Code ne sont pas encore épinglés en version
exacte par `infra/cloud-init.yaml`. `infra/` appartient à l'utilisateur.

## Modèles et services d'IA

| Usage | Modèle | Fournisseur | Accès |
|---|---|---|---|
| Agents constructeur et correcteur | opus | Anthropic | abonnement Claude Code |
| Agent testeur | sonnet | Anthropic | abonnement Claude Code |
| Relecteur de sécurité | fable | Anthropic | API, clé dédiée, plafond 10 $ par mois |
| FinBot | à relever au lot 1 | OpenAI | API, clé dédiée, plafond 10 $ par mois |

## Agents, commandes, hooks, plugins, serveurs MCP

| Nom | Type | Origine | Outils | Audit |
|---|---|---|---|---|
| constructeur | agent Claude Code | ce dépôt (`_installation/agents/`) | Read, Edit, Write, Grep, Glob, Bash | relu par l'utilisateur avant copie |
| correcteur | agent Claude Code | ce dépôt | Read, Edit, Write, Grep, Glob, Bash | idem |
| testeur | agent Claude Code | ce dépôt | Read, Grep, Glob, Bash (seul à lancer docker) | idem |
| /orchestrer | commande | ce dépôt (`_installation/commands/`) | — | idem |

Écart ouvert au 24 novembre 2026 : la session Claude Code de la VM a des connecteurs
claude.ai branchés (Gmail, Google Calendar, Google Drive, Qonto) et un plugin `easel`.
Aucun n'a d'audit. Décision attendue de l'utilisateur avant l'ajout de FinBot
(voir `docs/plan-de-travail.md`).

## Cibles tierces

| Nom | Source | SHA épinglé | Licence | Depuis |
|---|---|---|---|---|
| OWASP FinBot CTF | à vérifier au lot 1 | — | — | — |
| Damn Vulnerable MCP Server | à vérifier au lot 2 | — | — | — |
| CI/CD Goat | à vérifier au lot 9 | — | — | — |
