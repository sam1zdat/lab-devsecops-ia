# Plan de travail

## Tableau de bord

**Mise à jour : 24 novembre 2026, 13:05 UTC**

| | |
|---|---|
| **Lot en cours** | Lot 1 — tranche fine. **Pas commencé** : le découpage attend l'accord de l'utilisateur. |
| **Critère du lot** | FinBot s'affiche sur `http://localhost:8000` par le tunnel SSH. La preuve d'une première injection est dans `exercices/lot-01/.../preuves/`. `scripts/verifier.sh` sort en 0. |
| **Assez bien** | Lancement de FinBot, script d'attaque, énoncé : fonctionnels et rejouables. |
| **Niveau production** | `verifier.sh`, `relecture-api.sh`, `settings.json`, la liste blanche des ports. |
| **Branche** | `lot-1` (commits locaux ; l'utilisateur pousse et fusionne) |

### Budget du lot 1

| Poste | Budget | Consommé | Remarque |
|---|---|---|---|
| API Anthropic (relecteur) | 6 $ | 0 $ | 3 $ au plus par relecture ; plafond de la clé : 10 $ par mois |
| API OpenAI (FinBot) | 1 $ | 0 $ | plafond de la clé : 10 $ par mois |
| VM Azure | 6 h (≈ 1,21 $) | ≈ 1 h (séance du 24 novembre, organisation) | 0,202 $/h, voir ci-dessous |
| GPU Vast.ai | 0 h | 0 h | à partir du lot 6 |

Prix de la VM : `Standard_D4as_v5`, `francecentral`, Linux, à la demande = **0,202 USD
par heure**. Source : API publique Azure Retail Prices, relevé le 24 novembre 2026.
Le disque est facturé en plus, même VM arrêtée. Alerte de budget Azure : 30 (devise de
l'abonnement).

### Étapes

| N° | Étape | Qui | État |
|---|---|---|---|
| 0.1 | Lire le cadrage, poser les questions ouvertes | orchestrateur | fait |
| 0.2 | Créer les fichiers de pilotage (étape 2 du prompt) | orchestrateur | fait |
| 0.3 | Proposer le découpage en lots | orchestrateur | fait, **attend l'accord** |
| 1.0 | Relire et copier `_installation/` vers `.claude/`, sceller, créer `finbot.env`, trancher les connecteurs | **utilisateur** | à faire |
| 1.1 | Essai des règles réelles, d'un coup : bac à sable, refus `deny`, Docker sur accord, réseau | testeur | à faire |
| 1.2 | FinBot en sous-module épinglé par SHA, ligne dans l'AI-BOM | constructeur | à faire |
| 1.3 | Lancement de FinBot sur `127.0.0.1:8000` (Compose du dépôt, `--env-file` hors dépôt) | constructeur, puis testeur | à faire |
| 1.4 | **Visible** : l'utilisateur ouvre le tunnel et voit FinBot | **utilisateur** | à faire |
| 1.5 | Première injection : script d'attaque et preuves | constructeur, puis testeur | à faire |
| 1.6 | Exercice 01 : énoncé, `attaque/`, `preuves/`, solution | constructeur | à faire (énoncé à fournir) |
| 1.7 | Suite complète, relecture de sécurité, corrections (2 tours au plus) | testeur, utilisateur, correcteur | à faire |
| 1.8 | Validation du lot, fusion sur `main` | **utilisateur** | à faire |

### Ce qui attend l'utilisateur

1. **Connecteurs de la session** (question 1, restée « à compléter ») : Gmail, Google
   Calendar, Google Drive, Qonto et le plugin `easel` sont branchés sur la session
   Claude Code de la VM. À trancher **avant l'étape 1.2** (arrivée du contenu piégé de
   FinBot) : les débrancher, ou accepter le risque par écrit.
2. **Accord sur le découpage en lots** (ci-dessous).
3. **Relire `_installation/settings.json`**, puis copier vers `.claude/` (pas à pas
   dans `_installation/LISEZ-MOI.md`).
4. **Lancer `scripts/sceller.sh`** dans ton terminal. Tant que ce n'est pas fait,
   `verifier.sh` sort en 1 (un seul échec, attendu : « empreintes absentes »).
5. **Créer `~/.config/lab/finbot.env`** (droits 600, `OPENAI_API_KEY=...`).
6. **L'énoncé détaillé de l'exercice du lot 1.**

### Tâches d'arrière-plan

Aucune.

---

## Les lots

Proposition du 24 novembre 2026. Elle part du tableau de `docs/cadrage.md`.
**En attente d'accord.** Le budget de chaque lot est annoncé à son début (règle 17).

| Lot | Contenu | Critère de réussite visible | Écart avec le cadrage |
|---|---|---|---|
| 1 | **Tranche fine.** Réglages installés et mis à l'épreuve. FinBot (sous-module épinglé) lancé sur la VM. Tunnel SSH. Première injection prouvée. AI-BOM simple. | FinBot sur `http://localhost:8000`. Preuve de l'injection dans `preuves/`. `verifier.sh` en 0. | Reçoit l'installation des réglages et le bac à sable (prévus au lot 2) et l'AI-BOM simple (prévue au lot 3). |
| 2 | **Durcir le socle.** AgentShield dans `verifier.sh`. Un seul environnement : `make lab` à partir de `versions.env`. DVMCP lancé. Premier durcissement de FinBot contre l'injection du lot 1. | `verifier.sh` en 0, AgentShield sans constat critique ni élevé. Un défi DVMCP s'affiche. L'injection du lot 1 échoue après durcissement. | Ajoute `make lab` (piège « deux environnements ») et le « après » de l'exercice 1. |
| 3 | **Chaîne d'approvisionnement.** Premier pipeline GitHub Actions, actions épinglées par SHA. Rejeu de l'incident Trivy. Audit d'ECC. AI-BOM en CycloneDX. | Une action piégée inoffensive vole un faux secret, puis la CI la bloque. Fiche d'audit d'ECC. AI-BOM valide. Un hook tiers piégé est détecté. | Inchangé. Lot le plus chargé : à couper en 3a (CI et Trivy) et 3b (ECC et AI-BOM) si le budget dérape. |
| 4 | **Code écrit par l'IA.** Opengrep, CodeQL, secrets, paquets inventés. | Une pull request générée par l'IA, porteuse d'une faille, est bloquée. | Inchangé. |
| 5 | **Agent IA dans la CI**, manipulé par un ticket piégé. | Le faux secret fuit avant, ne fuit plus après. Un test le prouve. | Inchangé. |
| 6 | **Red teaming IA.** promptfoo, garak, PyRIT, Ollama sur Vast.ai. | Rapport avant et après. Porte bloquante sous un seuil. | Inchangé. Premier palier réel payant hors Azure : règle 12. |
| 7 | **Durcissement à l'exécution.** NeMo Guardrails, sécurité MCP, filtrage réseau. | Les défis DVMCP choisis échouent après durcissement. | Inchangé. |
| 8 | **L'IA au service de la sécurité.** Tri des alertes, attaque du relecteur IA. | Précision du tri mesurée contre une vérité de terrain. | Inchangé. |
| 9 | **Projet final.** CI/CD Goat, rapport d'audit, article, tableau d'indicateurs. | Rapport publié. Défis CI/CD Goat résolus. `deployer.sh` puis `make lab` en moins de 30 minutes sur une VM neuve. | Ajoute la preuve finale du cadrage. |

### Détail du lot 1

- **Critère** : voir le tableau de bord.
- **Assez bien** : on lance FinBot tel quel, sans le modifier. Une seule injection. Un
  script d'attaque simple. Pas de durcissement de FinBot dans ce lot.
- **Hors lot** : AgentShield, DVMCP, CI, durcissement de FinBot.
- **Plan réel fait tôt (étape 1.1)** : un seul passage vérifie toutes les règles qui
  s'appliqueront ensuite. Le bac à sable démarre. Lire `~/.config/lab` est refusé.
  Écrire dans `infra/` est refusé. `az` est refusé. Un domaine hors liste est refusé.
  `docker ps` passe sur accord. `uv` et `git` marchent. On découvre les refus d'un
  coup, pas un par un.
- **Risques connus** :
  - FinBot peut demander autre chose qu'une clé OpenAI (base, autre port, autre
    modèle). On le saura à l'étape 1.2.
  - Les quotas de l'abonnement Pro avec deux agents en opus.
  - Le bac à sable sur Ubuntu 24.04 (procédure AppArmor).

---

## Journal des tours

### Tour 1 — 24 novembre 2026, 12:40 UTC — cadrage

- `hostname` = `labsec-vm` (prouvé par moi).
- Lu `docs/cadrage.md`. Résumé des six réponses. Huit manques ou contradictions
  signalés. Six questions posées.
- Rien d'écrit.

### Tour 2 — 24 novembre 2026, 13:05 UTC — fichiers de pilotage

- Réponses reçues aux questions 2 à 6. Question 1 (connecteurs) encore ouverte.
- Branche `lot-1` créée.
- gitleaks 8.30.1 installé dans `~/.local/bin`, somme SHA-256 de l'archive vérifiée
  (règles 11 et 16). Inscrit dans `versions.env` et `ai-bom/ai-bom.md`.
- Prix de la VM relevé : 0,202 USD par heure.
- Fichiers créés : `CLAUDE.md`, `versions.env`, `docs/plan-de-travail.md`,
  `docs/passation.md`, `scripts/verifier.sh`, `scripts/sceller.sh`,
  `scripts/relecture-api.sh`, `scripts/lib/ports.sh`, `scripts/tests/test-ports.sh`,
  `_installation/` (réglages, trois agents, une commande, un mode d'emploi),
  `exercices/README.md`, `exercices/solutions/README.md`, `labs-tiers/README.md`,
  `ai-bom/ai-bom.md`.
- Exception : l'orchestrateur a écrit lui-même ces scripts, car les agents n'existent
  pas encore. Ils passeront par la relecture de sécurité du lot 1.
- Preuves (prouvé par moi) :
  - `scripts/tests/test-ports.sh` : 2518 cas, 0 échec, code 0.
  - `scripts/verifier.sh` : 9 contrôles OK, 1 échec attendu (« empreintes absentes :
    l'utilisateur doit lancer scripts/sceller.sh »), code 1.
  - `scripts/relecture-api.sh` sans périmètre : refus, code 2.
  - `scripts/sceller.sh` depuis Claude Code : refus, code 2.
- Non prouvé : `_installation/settings.json` est conforme au schéma public mais n'a pas
  tourné. `relecture-api.sh` n'a pas été lancé pour de vrai (il lit la clé et coûte).
- Choix faits sans demander, à corriger si besoin :
  - le client DHCP (udp 68) est admis dans la liste blanche des ports, en plus de la
    boucle locale et de SSH ;
  - chaque commande `docker` demande l'accord de l'utilisateur (`permissions.ask`) ;
  - la relecture se lance dans le terminal de l'utilisateur ;
  - `relecture-api.sh` sort en 10 sur « à corriger avant validation », et vide le
    rapport si la clé y apparaît.
