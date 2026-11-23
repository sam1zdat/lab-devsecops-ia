# Lab DevSecOps × IA

Un lab pour apprendre à sécuriser une chaîne DevOps à l'ère de l'IA : attaquer puis
durcir une application à agents, des serveurs MCP et une CI/CD où l'IA écrit, relit et
teste le code.

> **Avertissement** : ce dépôt contiendra des applications volontairement vulnérables et
> des charges d'attaque. À n'utiliser que dans l'environnement isolé décrit ici. Ne
> l'attaquez jamais vers un système tiers.

## Démarrer

Suivez [docs/guide-seance-1.md](docs/guide-seance-1.md).

## Contenu (socle d'infrastructure)

| Chemin | Rôle |
|---|---|
| `infra/main.bicep` | VM Azure du lab : réseau, NSG limité à votre IP, Trusted Launch, arrêt automatique, alerte de budget |
| `infra/cloud-init.yaml` | Préparation de la VM : Docker (ports sur 127.0.0.1 par défaut), SSH durci, outils |
| `infra/deployer.sh` | Déploiement, avec aperçu des changements et confirmations |
| `infra/demarrer.sh`, `infra/arreter.sh` | Début et fin de séance (le calcul n'est facturé que VM démarrée) |
| `infra/maj-ip.sh` | Met à jour la règle SSH si votre IP change |
| `infra/detruire.sh` | Supprime tout, avec confirmation et preuve |
| `docs/cadrage.md` | Réponses aux six questions, bac à sable, niveaux d'exigence, preuve finale, lots |
| `docs/prompt-orchestration-v4.md` | Le prompt à coller dans Claude Code (sur la VM) |
| `docs/guide-seance-1.md` | Pas à pas de la première séance |

Les fichiers de pilotage (`CLAUDE.md`, plan de travail, agents, `scripts/verifier.sh`,
`exercices/`…) seront créés par Claude Code au lot 1, après votre validation. Les
fichiers destinés à `.claude/` arrivent dans `_installation/` : vous les copiez vous-même.
