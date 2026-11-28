# Cadrage du lab DevSecOps × IA

[← Accueil](../README.md)

Version 4 — 23 novembre 2026. Validé par l'utilisateur : abonnement Azure personnel,
région France Central, SSH limité à une IP, clé OpenAI dédiée plafonnée à 10 $,
AgentShield dans les contrôles, audit des outils d'agents (ECC), règle d'autonomie 11 avec
accord réservé aux points sensibles, premier lab en « tranche fine ».

Vocabulaire (28 novembre 2026) : le mot « lab » remplace « lot ». Le Lab N du cadrage est le dossier `lab-NN-nom/` du dépôt.

## Réponses aux six questions du prompt v4

### 1. Le but

Construire un lab reproductible de sécurité applicative DevSecOps à l'ère de l'IA :
attaquer puis durcir une application à agents (OWASP FinBot CTF), des serveurs MCP
(Damn Vulnerable MCP Server) et une chaîne CI/CD où l'IA écrit, relit et teste le code.
Le lab sert à apprendre et de vitrine portfolio : dépôt public, rapport d'audit, article.

### 2. Le premier résultat visible

FinBot affiché dans le navigateur du PC, à l'adresse `http://localhost:8000`, par un
tunnel SSH vers la VM. Puis une première injection de prompt réussie contre FinBot, avec
sa trace (requête, réponse, ce qui prouve le succès) dans `lab-01-finbot/preuves/`.

### 3. Langages et outils

- Python (uv), Bash, Bicep, Docker Compose, GitHub Actions.
- Claude Code (abonnement Pro) pour les agents de développement ; API Anthropic pour le
  relecteur ; API OpenAI pour FinBot ; Ollama sur GPU Vast.ai à partir du Lab 6.
- Sécurité : gitleaks, Opengrep, CodeQL, Trivy (épinglé par SHA), Syft/Grype, Cosign,
  AgentShield, promptfoo, garak, PyRIT, NeMo Guardrails, ModelScan, fickling.

### 4. L'environnement réel, ce qui est irréversible ou payant

| Environnement | Payant | Irréversible |
|---|---|---|
| Azure : groupe `rg-lab-devsecops-ia` (VM D4as_v5, disque, IP, réseau, budget) | Oui : la VM démarrée (≈ 0,11 à 0,36 $/h selon la région), le disque même VM arrêtée | `infra/detruire.sh` (suppression du groupe) |
| API Anthropic (relecteur), API OpenAI (FinBot) | Oui, à l'usage, clés plafonnées | Non |
| GitHub (dépôt privé, puis public sur décision) | Non | Rendre public, fusionner sur `main`, réécrire l'historique |
| Vast.ai (à partir du Lab 6) | Oui : GPU à l'heure, stockage même arrêté | Destruction d'instance |

### 5. La machine

VM Azure `Standard_D4as_v5` : 4 vCPU, 16 Go de RAM, disque de 128 Go, Ubuntu 24.04
(22.04 en repli). Le parallélisme des tests lourds est borné par les 16 Go.

### 6. Ce qui revient à l'utilisateur seul

- Les droits : Azure, GitHub (clé de déploiement), Vast.ai, Anthropic, OpenAI.
- Les secrets : `~/.config/anthropic/`, `~/.config/lab/`, `~/.ssh/`.
- Les dossiers : `infra/`, `.claude/` (installé depuis `_installation/`).
- La validation de chaque lab, toute suppression, toute dépense, toute publication,
  toute sortie du bac à sable, tout outil d'agent tiers.

## Le bac à sable

**Autorisé** : la VM du lab (aucune identité Azure), le dépôt du lab, les conteneurs de
la VM (ports sur 127.0.0.1), les API Anthropic et OpenAI via les clés dédiées, GitHub
via la clé de déploiement, et à partir du Lab 6 une VM Vast.ai joignable par tunnel.

**Jamais** : le PC de l'utilisateur, ses autres dépôts, comptes et abonnements ; toute
autre ressource Azure ; tout système tiers ; un port public autre que SSH ; `az`,
`vastai` et `infra/` ; `.claude/` ; un outil d'agent tiers sans audit ni accord.

## « Assez bien » et niveau production

**Assez bien** : l'application vulnérable (code tiers), les scripts d'attaque,
l'interface, les textes des exercices. Fonctionnels et reproductibles.

**Niveau production** : la chaîne CI/CD et ses portes, la gestion des secrets,
l'épinglage par SHA, les droits des jetons, l'isolation réseau, `verifier.sh`, les
garde-fous (listes blanches et tests de variantes), les scripts d'infrastructure, le
relecteur API.

## La preuve finale du projet

- `infra/deployer.sh` puis `make lab` installent tout sur une VM neuve en moins de 30 min.
- Pour chaque exercice : l'attaque réussit avant, échoue après, et un test le prouve
  dans la CI.
- Le pipeline GitHub Actions est vert, avec ses portes. Une pull request piégée est bloquée.
- Un tableau d'indicateurs : attaques réussies avant et après, par catégorie OWASP.
- `infra/detruire.sh` supprime tout : `az group exists` répond `false`.

## Labs

| Lab | Contenu | Critère de réussite visible |
|---|---|---|
| 1 | **Tranche fine** : fichiers de pilotage, FinBot (sous-module épinglé) lancé sur la VM, tunnel SSH, première injection, `verifier.sh` minimal | FinBot s'affiche sur `http://localhost:8000` via le tunnel. La preuve de la première injection est dans `preuves/`. `verifier.sh` sort en 0. |
| 2 | **Durcir le socle** : installation des réglages depuis `_installation/`, bac à sable actif, AgentShield dans `verifier.sh`, DVMCP lancé | `verifier.sh` sort en 0 avec AgentShield sans constat critique ni élevé. Un défi DVMCP s'affiche. |
| 3 | **Chaîne d'approvisionnement** : rejeu de l'incident Trivy, audit d'ECC, AI-BOM | Une action piégée inoffensive vole un faux secret, puis la CI la bloque. Fiche d'audit d'ECC et AI-BOM présentes. Un hook tiers piégé est détecté. |
| 4 | **Code écrit par l'IA** : Opengrep, CodeQL, secrets, paquets inventés | Une pull request générée par l'IA, porteuse d'une faille, est bloquée. |
| 5 | **Agent IA dans la CI** manipulé par un ticket piégé | Le faux secret fuit avant, ne fuit plus après, et un test le prouve. |
| 6 | **Red teaming IA** : promptfoo, garak, PyRIT, Ollama sur Vast.ai | Rapport avant/après, porte bloquante sous un seuil. |
| 7 | **Durcissement à l'exécution** : NeMo Guardrails, sécurité MCP, filtrage réseau | Les défis DVMCP choisis échouent après durcissement. |
| 8 | **L'IA au service de la sécurité** : tri des alertes, attaque du relecteur IA | Précision du tri mesurée contre une vérité de terrain. |
| 9 | **Projet final** : CI/CD Goat, rapport d'audit, article | Rapport publié, défis CI/CD Goat résolus. |
