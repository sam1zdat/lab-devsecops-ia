# Journal de bord

À lire à chaque reprise. Les séances les plus récentes sont en haut. Retour à l'[accueil](README.md).

## Prochaine action

Tout se passe **sur la VM**. Pour la démarrer : `bash infra/demarrer.sh` sur le PC.

**1. Passer au jeton : [Lab 0, étape G](lab-00-environnement/README.md#g-se-connecter-par-jeton-sans-connecteurs).** Dans Claude Code, tapez `/logout`. Puis lancez `claude setup-token` et rangez le jeton avec les commandes de l'étape G.

**2. Récupérer la nouvelle organisation du dépôt :**

```bash
cd ~/lab-devsecops-ia && git status
git pull --no-rebase --no-edit
```

`git status` doit être propre avant le `git pull`. Sinon, faites d'abord l'action 3 et demandez à Claude Code de faire son commit. Si un message contient `CONFLICT`, arrêtez-vous là et demandez de l'aide. Ne forcez rien.

**3. Relancer Claude Code en reprenant la conversation :**

```bash
tmux attach -t lab || tmux new -s lab
source ~/.config/lab/env && cd ~/lab-devsecops-ia && claude --continue
```

Vérifiez `/mcp` (aucun connecteur), coupez le mode auto avec **Shift+Tab**, puis collez ce message :

```text
Le dépôt a été réorganisé sur le PC. Relis README.md, JOURNAL.md et
reference/prompt-claude-code.md. Puis propose-moi, sans rien exécuter :
1. le déplacement de tes fichiers de docs/ vers reference/ ;
2. le remplacement du mot « lot » par « lab » dans tes fichiers ;
3. le rangement de exercices/ : les labs sont maintenant à la racine (lab-NN-nom/).
Attends mon accord avant d'agir.
```

**4. Finir le [Lab 0](lab-00-environnement/README.md#mission)** : étapes H à J.

## Où j'en suis

| Lab | État | Reste à faire |
|---|---|---|
| [0 — Environnement](lab-00-environnement/README.md) | En cours | Étapes G à J. Le détail est dans le tableau « Mission » du lab |
| 1 — FinBot | Commencé, sur la version hébergée | Ouvrir « AI Assistant », puis le défi Recon |

## Séances

### 28 novembre 2026

- Dépôt réorganisé : une seule porte d'entrée (`README.md`), un dossier par lab, ce journal. Le mot « lab » remplace « lot » partout.
- Lab 0 rédigé puis relu : commandes copiables sans piège, « où » faire chaque étape, réponses repliées, schéma de l'environnement. Le guide de la séance 1 y est fusionné.
- Réorganisation envoyée sur GitHub depuis le PC.

### À partir du 23 novembre 2026

- Lab 0, étapes A à F faites : VM `labsec-vm` déployée sur l'abonnement personnel, seul SSH ouvert, clé de déploiement limitée au dépôt, Claude Code 2.1.325 installé depuis le dépôt apt signé.
- Trois incidents, tous corrigés (détails dans le Lab 0, « Retour d'expérience ») : mauvais abonnement Azure, clé GitHub ajoutée au compte, connecteurs hérités par Claude Code.
- Lab 1 : compte vendeur créé sur le FinBot hébergé (owasp-finbot-ctf.org), en attente de revue par l'IA.

### Modèle d'entrée

À copier en haut de « Séances » à la fin de chaque séance :

```text
### JJ mois AAAA

- Lab et étape :
- Fait :
- Arrêt à :
- Prochaine action :
```

## À faire plus tard

- [ ] Sur la VM : `sudo apt update && sudo apt upgrade claude-code` à la prochaine séance.
- [ ] Relire avec Claude `_installation/settings.json` avant de le copier dans `.claude/` (Lab 2).
- [ ] Garder une seule copie du dépôt sur le PC : ce dossier Windows, ou un dossier WSL (`~/lab-devsecops-ia`, conseillé). Supprimer l'autre.
- [ ] Avant de rendre le dépôt public : vérifier l'adresse e-mail des commits (`git log --format=%ae | sort -u`) et relire chaque dossier `preuves/`.
