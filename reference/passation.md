# Passation : reprendre le projet

Pour une personne ou un agent qui arrive. Lire aussi `CLAUDE.md` et le tableau de bord
de `docs/plan-de-travail.md`.

## Reprendre une séance

### Sur ton PC

1. **Démarrer la VM** : `infra/demarrer.sh`. Le script met à jour la règle SSH si ton
   IP a changé, démarre la VM et affiche son adresse IP. Toi seul lances `infra/`.
2. **Se connecter** : VS Code en **Remote-SSH** vers `labadmin@<IP>`, ou
   `ssh labadmin@<IP>`.
3. **Rouvrir les tunnels**, dans un terminal du PC, à laisser ouvert :

   ```bash
   ssh -N -L 8000:127.0.0.1:8000 labadmin@<IP>     # FinBot -> http://localhost:8000
   ```

   Un tunnel par service. La liste grandit avec les lots :

   | Service | Port sur la VM | Adresse sur le PC | Depuis |
   |---|---|---|---|
   | FinBot | 127.0.0.1:8000 | `http://localhost:8000` | lot 1 |

### Sur la VM

4. **Vérifier la machine** : `hostname` doit répondre `labsec-vm`. Sinon, arrêter.
5. **Vérifier l'état** : `cd ~/lab-devsecops-ia && git status && scripts/verifier.sh`.
6. **Relancer les conteneurs** : ils ne redémarrent pas seuls. Le testeur les relance
   avec le script du dépôt (créé au lot 1, étape 1.3 ; la commande sera notée ici).
7. **Lancer Claude Code** dans le dépôt, puis `/orchestrer`. L'orchestrateur relit le
   tableau de bord, cette passation et le journal des tours.

### En fin de séance

1. Le testeur arrête les conteneurs. Aucune tâche d'arrière-plan ne reste.
2. Le tableau de bord est à jour. Un commit est fait.
3. Tu pousses la branche du lot : `git push origin lot-1`.
4. Tu arrêtes la VM : `infra/arreter.sh`. Le disque reste facturé.
5. À partir du lot 6 : tu **détruis** l'instance Vast.ai.

## Où sont les choses

| Quoi | Où |
|---|---|
| Règles | `CLAUDE.md` |
| Tableau de bord, lots, journal | `docs/plan-de-travail.md` |
| Périmètre et réponses de départ | `docs/cadrage.md` |
| Contrôles automatiques | `scripts/verifier.sh` |
| Relecture de sécurité | `scripts/relecture-api.sh` (dans ton terminal) |
| Rapports de relecture | `~/.local/share/lab-devsecops-ia/relectures/` |
| Empreintes de `infra/` et `.claude/` | `~/.local/share/lab-devsecops-ia/empreintes.sha256` (écrites par `scripts/sceller.sh`) |
| Versions des outils | `versions.env` |
| Inventaire | `ai-bom/ai-bom.md` |
| Réglages à copier dans `.claude/` | `_installation/` (voir son `LISEZ-MOI.md`) |
| Journaux | `journaux/` (ignoré par Git) |
| Fichiers écartés | `_a_supprimer/` |
| Clés | `~/.config/anthropic/cle-lab`, `~/.config/lab/openai`, `~/.config/lab/finbot.env`. Droits 600. Aucun agent ne les lit. |

## Ce qu'il faut savoir sur la VM

- 4 cœurs, 16 Go de mémoire, 128 Go de disque, Ubuntu 24.04. Pas d'identité Azure.
- `labadmin` est dans les groupes `docker` et `sudo`. Tous les agents tournent sous ce
  compte. « Seul le testeur lance Docker » est donc une règle de conduite, renforcée
  par une demande d'accord à chaque commande `docker`. Ce n'est pas un droit du système.
- Outils installés hors du dépôt : `gitleaks` 8.30.1 dans `~/.local/bin`.
- Prix : 0,202 USD par heure, VM démarrée (relevé le 24 novembre 2026).

## Si `verifier.sh` échoue

| Message | Quoi faire |
|---|---|
| empreintes de référence absentes | Tu lances `scripts/sceller.sh` dans ton terminal. |
| `infra/` ou `.claude/` diffère | Regarder `journaux/verifier-empreintes.log`. Changement voulu : tu rescelles. Sinon : un agent a touché un dossier interdit, on s'arrête. |
| port en écoute interdit | Un service écoute ailleurs que sur `127.0.0.1`. Le testeur l'arrête. On corrige le fichier Compose. |
| gitleaks : secret | Ne pas pousser. Regarder le journal (les valeurs y sont masquées). Révoquer la clé si elle est réelle. |
| `ANTHROPIC_API_KEY` présente | `unset ANTHROPIC_API_KEY`, puis la retirer du fichier de profil cité. |
| outil absent | L'installer depuis sa source officielle, à la version de `versions.env`. |

## Pièges déjà rencontrés (projet précédent)

À relire avant chaque lot.

1. **Peaufiner la sécurité d'une pièce pendant des jours avant le premier résultat
   visible.** Faire d'abord une tranche fine de bout en bout, puis durcir.
2. **Découvrir les refus de l'environnement réel un par un.** Faire un plan réel très
   tôt, et vérifier d'un coup toutes les règles qui s'appliqueront (lot 1, étape 1.1).
3. **Deux environnements d'exécution différents pour les tests et pour le vrai
   lancement.** Un seul, créé par un script du dépôt à partir d'un fichier de versions
   (`versions.env`).
4. **Une garde par filtrage de commandes trop ambitieuse.** Elle reste contournable et
   gêne le travail courant. Garde courte et lisible. La vraie barrière, ce sont les
   droits de l'identité et les contrôles du script lui-même.
5. **Un agent qui annonce un résultat que personne n'a rejoué.** L'orchestrateur
   rejoue, et sépare « prouvé par moi » de « dit par l'agent ».
6. **Un agent qui juge son propre travail.** Le relecteur est un autre processus, et il
   ne corrige pas.
7. **Le parallélisme réglé sur le nombre de cœurs sans regarder la mémoire.** Ici :
   16 Go. Deux tâches lourdes à la fois, au plus.
8. **Des tâches d'arrière-plan oubliées, un tableau de bord en retard sur la réalité.**
   On les ferme et on met à jour à chaque fin de tour.
9. **Des fichiers de journal à la racine du dépôt.** Tout va dans `journaux/`, ignoré
   par Git. `verifier.sh` le contrôle.
10. **Demander son état à un agent en plein travail.** La ligne d'état suffit.

## Pièges propres à ce lab

11. **`ANTHROPIC_API_KEY` exportée dans le shell.** Elle passe avant l'abonnement et
    facture l'API sans prévenir. Seul `scripts/relecture-api.sh` la lit, pour un seul
    processus. `verifier.sh` le contrôle.
12. **Le groupe `docker` équivaut à root** et contourne le bac à sable de Claude Code.
    Seul le testeur lance Docker, sur ton accord à chaque commande.
13. **Les étiquettes de version des actions GitHub peuvent être remplacées** (incident
    Trivy, mars 2026). Épingler par SHA complet.
14. **Sur Ubuntu 24.04, le bac à sable peut demander la procédure AppArmor** de la
    documentation officielle. Ne jamais désactiver la protection au niveau du système.
15. **Claude dans VS Code en local au lieu de Remote-SSH** : les agents travaillent sur
    le PC. Vérifier `hostname` à chaque reprise.
16. **Vast.ai (à partir du lot 6) facture le stockage même instance arrêtée.** Détruire
    en fin de séance.
17. **Un hook tiers s'exécute automatiquement.** Un plugin installé sans audit est un
    accès direct à la machine.

## Pièges trouvés dans ce projet

18. **Des connecteurs personnels branchés sur la session de la VM** (24 novembre 2026) :
    Gmail, Google Calendar, Google Drive, Qonto, plugin `easel`. Le lab contient des
    injections de prompt volontaires : une injection réussie aurait ces accès. Décision
    de l'utilisateur attendue avant l'arrivée de FinBot.
19. **Dans `settings.json`, un chemin absolu du bac à sable s'écrit `//tmp`.** Un seul
    `/` veut dire « relatif au fichier de réglages ».
20. **Le bac à sable n'écrit que dans le dépôt et `/tmp`.** Un outil qui écrit son
    cache dans `~` échoue : on déplace le cache (`UV_CACHE_DIR` pour `uv`).
21. **Les commandes Docker qui affichent l'environnement** (`docker compose config`,
    `docker inspect`, `docker exec ... env`) montrent la clé OpenAI de FinBot. Le
    testeur ne les lance pas sur un conteneur qui porte une clé.
