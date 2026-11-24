# Installation des réglages de Claude Code

Ces fichiers sont écrits par l'orchestrateur. **Toi seul les copies** dans `.claude/`,
après les avoir relus. Aucun agent ne touche `.claude/`.

## Contenu

| Fichier | Destination | Rôle |
|---|---|---|
| `settings.json` | `.claude/settings.json` | bac à sable, liste blanche réseau, règles `deny` |
| `agents/constructeur.md` | `.claude/agents/` | écrit le code (opus) |
| `agents/correcteur.md` | `.claude/agents/` | corrige les constats d'une relecture (opus) |
| `agents/testeur.md` | `.claude/agents/` | teste et lance Docker, sans Edit ni Write (sonnet) |
| `commands/orchestrer.md` | `.claude/commands/` | la commande `/orchestrer` : un tour de travail |

## Installer (dans ton terminal, pas dans Claude Code)

```bash
cd ~/lab-devsecops-ia
mkdir -p .claude/agents .claude/commands
cp _installation/settings.json .claude/settings.json
cp _installation/agents/*.md .claude/agents/
cp _installation/commands/*.md .claude/commands/
scripts/sceller.sh          # scelle infra/ et .claude/ pour verifier.sh
scripts/verifier.sh         # doit sortir en 0
```

Puis relance Claude Code. Si le bac à sable refuse de démarrer sur Ubuntu 24.04, suis
la procédure AppArmor de la documentation officielle
(`https://code.claude.com/docs/en/sandboxing`). Ne désactive jamais la protection au
niveau du système.

Après chaque changement voulu de `.claude/` ou de `infra/` : relance `scripts/sceller.sh`.

## Ce que fait `settings.json`, bloc par bloc

- **`sandbox.enabled` + `failIfUnavailable`** : chaque commande Bash tourne dans le bac
  à sable. S'il ne peut pas démarrer, Claude Code s'arrête au lieu de continuer sans.
- **`allowUnsandboxedCommands: false`** : un agent ne peut pas demander à sortir du bac
  à sable.
- **`excludedCommands: ["docker"]`** : Docker ne peut pas tourner dans le bac à sable.
  Il en sort donc. En échange, **`permissions.ask`** te demande ton accord à chaque
  commande `docker`. C'est voulu : le groupe `docker` équivaut à root.
- **`filesystem.allowWrite`** : écriture dans le dépôt (par défaut) et dans `/tmp`.
  `//tmp` est la bonne écriture d'un chemin absolu.
- **`filesystem.denyWrite`** : `infra/` et `.claude/` restent en lecture seule.
- **`filesystem.denyRead`** + **`permissions.deny` (Read)** : les dossiers de clés sont
  illisibles, par Bash comme par l'outil Read.
- **`credentials.envVars`** : si une clé se retrouvait quand même dans l'environnement,
  les commandes du bac à sable ne la verraient pas.
- **`network.allowedDomains`** : liste blanche. Tout autre domaine est refusé.
- **`permissions.deny` (Bash)** : `az`, `vastai`, `git push --force`. Garde courte et
  lisible. Elle évite l'erreur d'inattention. Elle ne prétend pas arrêter un attaquant :
  la vraie barrière, c'est que la VM n'a aucune identité Azure ni clé Vast.ai.
- **`env.UV_CACHE_DIR`** : `uv` écrit son cache dans `/tmp`, seul endroit permis hors
  du dépôt.

## Conséquences à connaître

1. **La relecture de sécurité se lance dans ton terminal** :
   `scripts/relecture-api.sh "<périmètre>"`. Depuis Claude Code, le script ne peut pas
   lire la clé (c'est le but). L'orchestrateur te donne la commande exacte, puis lit le
   verdict que tu lui rapportes.
2. **FinBot et sa clé OpenAI** : le testeur passe le *chemin*
   `~/.config/lab/finbot.env` à `docker compose --env-file`. Docker tourne hors du bac
   à sable, donc lit le fichier. Aucun agent n'en voit le contenu.
3. **`git push`** : le bac à sable cache `~/.ssh`. Les agents ne peuvent donc pas
   pousser. C'est toi qui pousses.
4. **Non vérifié par exécution** : ce fichier est conforme au schéma public des
   réglages, mais il n'a pas encore tourné. La première étape du lot 1 le met à
   l'épreuve (voir `docs/plan-de-travail.md`, étape 1.1).
