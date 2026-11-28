# Lab DevSecOps × IA

Apprendre à sécuriser une chaîne DevOps à l'ère de l'IA : attaquer puis durcir une application à agents, des serveurs MCP et une CI/CD où l'IA écrit, relit et teste le code.

> **Avertissement** : ce dépôt contiendra des applications volontairement vulnérables et des charges d'attaque. À n'utiliser que dans l'environnement isolé du Lab 0. Ne les lancez jamais contre un système tiers.

## Par où commencer

1. **Ouvrez [JOURNAL.md](JOURNAL.md)** : il dit où vous en êtes et quelle est la prochaine action.
2. **Ouvrez le lab en cours** dans la liste ci-dessous.
3. **Première fois ?** Commencez par le [Lab 0](lab-00-environnement/README.md).
4. **De retour après des mois ?** Lisez d'abord [Reprendre après une longue pause](#reprendre-après-une-longue-pause).

## Les labs, dans l'ordre

| Lab | Titre | Ce que vous faites |
|---|---|---|
| 0 | [Préparer un environnement sûr](lab-00-environnement/README.md) | Déployer une VM isolée, limiter chaque accès au strict nécessaire, installer Claude Code depuis une source signée |
| 1 | Attaquer un agent IA (FinBot) · `lab-01-finbot` | Lancer FinBot sur la VM, l'ouvrir par tunnel SSH, réussir une première injection de prompt et en garder la preuve |
| 2 | Durcir l'environnement des agents · `lab-02-durcir-agents` | Activer le bac à sable de Claude Code, auditer avec AgentShield, lancer le serveur MCP vulnérable (DVMCP) |
| 3 | Chaîne d'approvisionnement · `lab-03-chaine-appro` | Rejouer l'incident Trivy avec une action piégée inoffensive, puis la bloquer ; produire l'AI-BOM |
| 4 | Code écrit par l'IA · `lab-04-code-ia` | Faire bloquer par la CI une pull request générée par l'IA qui contient une faille |
| 5 | Un agent IA dans la CI · `lab-05-agent-ci` | Piéger un agent de CI avec un ticket malveillant, voir le faux secret fuir, puis empêcher la fuite |
| 6 | Red teaming IA · `lab-06-red-teaming` | Attaquer FinBot en série (promptfoo, garak, PyRIT), mesurer avant et après |
| 7 | Durcir à l'exécution · `lab-07-durcir-execution` | Garde-fous, sécurité MCP, filtrage réseau ; prouver que les défis DVMCP échouent |
| 8 | L'IA au service de la sécurité · `lab-08-ia-securite` | Faire trier des alertes par l'IA, mesurer sa précision, tenter de tromper le relecteur IA |
| 9 | Projet final · `lab-09-projet-final` | Résoudre CI/CD Goat, rédiger le rapport d'audit et l'article |

Un titre sans lien est une leçon pas encore écrite : le lien arrive avec la leçon. Chaque lab renvoie ici par son lien « ← Accueil ». Votre avancement n'est pas dans ce tableau : il est dans [JOURNAL.md](JOURNAL.md).

## Les trois endroits

![Le PC entre en SSH dans la VM du lab ; la VM sort vers GitHub, Anthropic et OpenAI avec une clé limitée pour chacun](lab-00-environnement/schema-environnement.png)

| Endroit | C'est quoi | Ce qu'on y fait |
|---|---|---|
| **PC** (dans WSL) | Votre poste | Lancer les scripts `infra/` (Azure), garder une copie du dépôt |
| **VM** `labsec-vm` | La machine isolée du lab, dans Azure | Faire travailler Claude Code, lancer Docker, attaquer et défendre |
| **GitHub** | Le dépôt `sam1zdat/lab-devsecops-ia` | Garder la copie de référence, qui relie le PC et la VM |

Pour savoir où vous êtes, regardez le début de la ligne du terminal : `labadmin@labsec-vm` veut dire « sur la VM ». Le dépôt existe donc à trois endroits. Règle simple : `git pull` avant de travailler, `git push` après.

## Une séance type

**Début** : sur le PC, à la racine du dépôt :

```bash
bash infra/demarrer.sh      # démarre la VM, met à jour la règle SSH, affiche la commande ssh
```

Lancez la commande `ssh` affichée, puis sur la VM :

```bash
tmux attach -t lab || tmux new -s lab
hostname                    # doit afficher labsec-vm
cd ~/lab-devsecops-ia && git pull
source ~/.config/lab/env && claude
```

**Fin** :

1. Mettez à jour [JOURNAL.md](JOURNAL.md) : où vous vous arrêtez, prochaine action.
2. Sur la VM : `git status`, puis `git push`.
3. Sur le PC : `bash infra/arreter.sh` (doit afficher « VM deallocated »).

## Reprendre après une longue pause

Vérifiez dans cet ordre. Chaque ligne dit quoi faire si la réponse est non.

| Question | Comment vérifier | Si non |
|---|---|---|
| Azure CLI vise-t-elle le bon abonnement ? | PC : `az account show --query name -o tsv` | `az login --use-device-code`, puis `az account set` |
| La VM existe-t-elle encore ? | PC : `az group exists -n rg-lab-devsecops-ia` | `false` : refaire le [Lab 0](lab-00-environnement/README.md), étapes C à I |
| Puis-je entrer en SSH ? | PC : `bash infra/demarrer.sh` | Il met à jour la règle SSH avec votre IP actuelle |
| La VM est-elle à jour ? | VM : `sudo apt update && sudo apt upgrade` | La commande fait la mise à jour |
| Le jeton de Claude Code marche-t-il encore ? | VM : `source ~/.config/lab/env && claude` | Il dure un an : refaire le Lab 0, étape G |
| Les clés API sont-elles encore actives ? | Consoles OpenAI et Anthropic | Refaire le Lab 0, étape H |

Les outils évoluent : chaque lab indique sa date de mise à jour dans sa fiche. Si une commande ne marche plus, regardez d'abord la documentation officielle de l'outil.

**Avant une longue pause, ou à la fin du projet.** Une VM arrêtée coûte encore son disque (environ 10 $ par mois). Pour ne plus rien payer : `bash infra/detruire.sh`. Il demande de taper le nom du groupe de ressources, puis prouve que tout a disparu. Poussez d'abord votre travail sur GitHub : ce qui n'est pas poussé disparaît avec la VM, comme la clé de déploiement, le jeton et les clés API rangés dessus. Le Lab 0 permet de tout reconstruire.

## Carte du dossier

| Dossier ou fichier | À quoi il sert | Quand l'ouvrir |
|---|---|---|
| `README.md` | Cette page : la porte d'entrée | Toujours en premier |
| `JOURNAL.md` | Où j'en suis, et la prochaine action | À chaque reprise |
| `lab-NN-nom/` | Une leçon : l'énoncé (`README.md`) et ses `preuves/` | Pendant le lab |
| `infra/` | Les scripts de la VM Azure : déployer, démarrer, arrêter, détruire | On les lance, pas besoin de les lire |
| `reference/` | Le cadrage du projet et le prompt de Claude Code | Seulement si besoin |

Créés plus tard par Claude Code, à partir du Lab 1 :

- `CLAUDE.md` : ses règles de travail ;
- `reference/plan-de-travail.md` et `reference/passation.md` : son tableau de bord et ses notes de reprise ;
- `scripts/` : les contrôles automatiques ;
- `labs-tiers/` : les applications vulnérables (FinBot, DVMCP, CI/CD Goat) ;
- `_installation/` : des réglages à relire avant de les copier dans `.claude/`.

## Comment est faite une leçon

Chaque lab suit les mêmes 9 parties, dans le même ordre : Fiche · Vue d'ensemble · Contexte et prédictions · Mission · Dépannage · Preuves · Ce qui protège · Retour d'expérience · Retenir. Les réponses sont repliées à la fin : ouvrez-les seulement après avoir essayé.
