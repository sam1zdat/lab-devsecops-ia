# Guide de la séance 1 — Mettre en route le lab

**Durée** : environ 1 h 30. **Coût** : quelques dizaines de centimes de VM.

**Critère de réussite de la séance** : la VM tourne, Docker fonctionne, seul le port SSH
est ouvert, Claude Code tourne sur la VM (`hostname` = `labsec-vm`) et vous a posé ses
questions de cadrage. En fin de séance, la VM est arrêtée et désallouée.

Les scripts sont en bash : sur Windows, utilisez WSL2.

---

## Étape 0 — Prérequis sur votre PC (15 min)

- [ ] **Azure CLI** installée, puis `az login` et `az account set -s <id de l'abonnement perso>`.
- [ ] **Une clé SSH** : `ssh-keygen -t ed25519` (si vous n'en avez pas déjà une).
- [ ] **Git**, et un compte GitHub.
- [ ] **Une clé API Anthropic dédiée au lab**, dans la Console Anthropic, avec une limite
      de dépense mensuelle basse (par exemple 10 $). Elle servira uniquement au relecteur.
- [ ] **Une clé OpenAI dédiée au lab**, dans un projet séparé, avec un plafond de 10 $.
      Elle servira à FinBot à partir du lot 1.

Gardez ces deux clés dans votre gestionnaire de mots de passe. Elles iront sur la VM à
l'étape 4, jamais dans le dépôt.

## Étape 1 — Mettre le dossier sur GitHub (10 min)

1. Décompressez l'archive `lab-devsecops-ia-lot0.zip`.
2. Sur github.com, créez un dépôt **privé** nommé `lab-devsecops-ia`, vide. Il passera en
   public plus tard, quand vous le déciderez.
3. Dans le dossier décompressé :

```bash
git init -b main
git add .
git commit -m "Lot 0 : socle d'infrastructure et cadrage"
git remote add origin git@github.com:<votre-compte>/lab-devsecops-ia.git
git push -u origin main
```

## Étape 2 — Déployer la VM (15 min)

```bash
EMAIL=votre@email.fr bash infra/deployer.sh
```

Le script :
1. vous demande de confirmer que c'est votre abonnement personnel ;
2. détecte votre IP publique et vous la fait confirmer ;
3. choisit Ubuntu 24.04 (ou 22.04 si besoin) ;
4. affiche l'**aperçu des changements** (what-if) et attend votre accord ;
5. déploie, puis affiche l'IP publique et la commande SSH.

Vous recevrez un e-mail 30 minutes avant chaque arrêt automatique (21 h).

## Étape 3 — Se connecter et vérifier le socle (10 min)

```bash
ssh labadmin@<ipPublique>
cloud-init status --wait          # attendre "status: done"
cat /var/log/lab-socle-pret       # date de fin de préparation
docker run --rm hello-world       # Docker fonctionne
sudo ss -tlnp                     # seul le port 22 doit écouter hors 127.0.0.1
```

Si `docker` refuse l'accès, déconnectez-vous et reconnectez-vous : votre ajout au groupe
docker prend effet à la connexion suivante.

## Étape 4 — Ranger les clés sur la VM (10 min)

Les commandes ci-dessous lisent la clé sans l'afficher ni l'écrire dans l'historique.

```bash
# Clé API Anthropic (relecteur uniquement)
read -rs -p "Clé API Anthropic du lab : " K && printf '%s' "$K" > ~/.config/anthropic/cle-lab && chmod 600 ~/.config/anthropic/cle-lab && unset K; echo

# Clé OpenAI (FinBot, à partir du lot 1)
read -rs -p "Clé OpenAI du lab : " K && printf '%s' "$K" > ~/.config/lab/openai && chmod 600 ~/.config/lab/openai && unset K; echo
```

**Important** : n'ajoutez jamais `export ANTHROPIC_API_KEY=...` dans `~/.bashrc`. Cette
variable passe avant votre abonnement : Claude Code facturerait alors l'API à votre insu.

## Étape 5 — Donner à la VM l'accès au seul dépôt du lab (10 min)

On utilise une **clé de déploiement** : elle ne donne accès qu'à ce dépôt.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/lab_deploy -N "" -C "vm-lab-devsecops-ia"
cat ~/.ssh/lab_deploy.pub
```

Sur GitHub : dépôt `lab-devsecops-ia` → Settings → Deploy keys → Add deploy key. Collez
la clé et cochez **Allow write access**. Puis, sur la VM :

```bash
cat >> ~/.ssh/config <<'EOF'
Host github-lab
  HostName github.com
  User git
  IdentityFile ~/.ssh/lab_deploy
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config
git clone git@github-lab:<votre-compte>/lab-devsecops-ia.git
cd lab-devsecops-ia
git config user.name "Votre nom"
git config user.email "votre@email.fr"
```

## Étape 6 — Installer Claude Code (10 min)

1. Ouvrez https://code.claude.com/docs/en/setup et copiez la **commande d'installation
   Linux officielle**. Lancez-la sur la VM.
2. Vérifiez : `claude --version`.
3. Créez un jeton lié à votre abonnement Pro : `claude setup-token`. Il affiche un lien à
   ouvrir dans le navigateur de votre PC, puis le jeton.
4. Rangez le jeton sans l'afficher :

```bash
read -rs -p "Jeton Claude Code : " T && printf 'export CLAUDE_CODE_OAUTH_TOKEN=%s\n' "$T" > ~/.config/lab/env && chmod 600 ~/.config/lab/env && unset T; echo
```

5. Vérifiez la compatibilité du bac à sable :

```bash
sysctl kernel.apparmor_restrict_unprivileged_userns
```

Si la valeur est `1`, appliquez la procédure AppArmor de la page
https://code.claude.com/docs/en/sandboxing (section Linux). Ne désactivez pas la protection
au niveau du système.

## Étape 7 — Lancer l'orchestration (15 min)

Deux façons de faire, sur la VM dans les deux cas.

**A. Avec VS Code (recommandé pour le confort)**
1. Installez l'extension **Remote - SSH** de Microsoft sur votre PC.
2. Connectez-vous à `labadmin@<ipPublique>` et ouvrez le dossier `~/lab-devsecops-ia`.
3. Ouvrez le **terminal intégré** (il tourne sur la VM) et lancez :

```bash
hostname                      # doit afficher labsec-vm
source ~/.config/lab/env
claude
```

Utilisez `claude` dans le terminal plutôt que le panneau de l'extension : le panneau ne
propose qu'une partie des fonctions (agents, skills, hooks), et son chargement des agents
du projet n'est pas documenté.

**B. En SSH simple, avec tmux**

```bash
tmux new -s lab
hostname                      # doit afficher labsec-vm
source ~/.config/lab/env
cd ~/lab-devsecops-ia
claude
```

Pour quitter tmux sans arrêter Claude Code : `Ctrl+b` puis `d`. Pour revenir :
`tmux attach -t lab`.

**Dans Claude Code, ensuite :**
1. Passez la session sur Fable : `/model fable`.
2. Ouvrez `docs/prompt-orchestration-v4.md`, copiez le bloc du prompt, et collez-le.
3. Claude Code doit lancer `hostname`, résumer `docs/cadrage.md`, puis vous poser
   **seulement les questions encore ouvertes** et attendre. **C'est le critère de
   réussite de la séance.**

## Étape 8 — Fin de séance (5 min)

Sur la VM :

```bash
cd ~/lab-devsecops-ia && git status && git push
exit
```

Sur votre PC :

```bash
bash infra/arreter.sh     # doit afficher "VM deallocated"
```

À la séance suivante : `bash infra/demarrer.sh`. Il met aussi à jour la règle SSH si
votre IP a changé.

## Checklist de la séance

- [ ] `cloud-init status` : done
- [ ] `docker run --rm hello-world` : OK
- [ ] `sudo ss -tlnp` : seul le port 22 écoute hors 127.0.0.1
- [ ] Clés rangées avec des droits 600, aucune dans `~/.bashrc`
- [ ] Dépôt cloné avec la clé de déploiement
- [ ] Claude Code lancé sur la VM (`hostname` = `labsec-vm`), questions de cadrage posées
- [ ] Travail poussé, VM désallouée
