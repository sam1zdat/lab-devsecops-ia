# Lab 0 — Préparer un environnement sûr

[← Accueil](../README.md) · Lab suivant : Lab 1 — FinBot (à venir)

**Dans cette leçon** : [Fiche](#fiche) · [Vue d'ensemble](#vue-densemble) · [Contexte et prédictions](#contexte-et-prédictions) · [Mission](#mission) · [Dépannage](#dépannage) · [Preuves](#preuves-à-garder) · [Ce qui protège](#ce-qui-protège) · [Retour d'expérience](#retour-dexpérience) · [Retenir](#retenir)

## Fiche

**Objectif** : disposer d'une machine de lab isolée où des agents IA peuvent travailler sans jamais hériter de vos accès personnels.

| Élément | Détail |
| --- | --- |
| Durée | 2 à 3 h, en une ou deux séances |
| Niveau | Débutant |
| Coût | VM allumée : environ 0,11 à 0,36 $ par heure. Disque : environ 10 $ par mois, même VM arrêtée. Les clés API ne servent qu'à partir du Lab 1 |
| Prérequis | Un PC (Windows avec WSL2, Mac ou Linux) ; un abonnement Azure **personnel** ; un compte GitHub ; un abonnement Claude Pro |
| Risques OWASP | LLM06:2025 — pouvoirs excessifs d'un agent ; LLM03:2025 — chaîne d'approvisionnement |
| Mise à jour | 28 novembre 2026. Écrit pour Ubuntu 24.04 et Claude Code 2.1.325 |

**À la fin du lab, vous savez** : déployer une VM décrite en Bicep avec un aperçu des changements, limiter chaque accès au strict nécessaire, installer un outil depuis une source signée, et vérifier ce qu'un agent peut réellement atteindre.

## Vue d'ensemble

![Environnement du lab : une seule entrée (SSH depuis votre IP), trois sorties avec chacune sa clé limitée, aucune identité Azure](schema-environnement.png)

Seul le port 22 entre, et seulement depuis votre IP. Chaque sortie utilise sa propre clé, limitée à un seul service : un agent manipulé ne peut toucher ni vos autres dépôts, ni vos comptes, ni l'abonnement Azure. C'est le **rayon d'action** (blast radius) le plus petit possible.

## Contexte et prédictions

**La situation réelle** : un agent IA de développement agit avec les droits de la session qui le lance. Branché sur votre poste ou sur votre compte, il hérite de vos fichiers, de vos clés et de vos connecteurs (messagerie, documents, banque). Les labs suivants l'exposent volontairement à des contenus piégés : il faut donc d'abord lui construire un environnement où une manipulation ne peut presque rien atteindre.

**Prédisez avant de commencer.** Écrivez une ligne par question, sur papier ou dans `preuves/predictions.txt`. Les réponses sont à la fin, dans [Retenir](#retenir).

1. Si Claude Code se connecte avec votre compte Claude habituel, à quoi aura-t-il accès en plus du modèle ?
2. Une clé SSH ajoutée à votre compte GitHub donne accès à quoi exactement ?
3. Sur une VM Azure sans identité managée, que peut faire un agent dans votre abonnement ?
4. Un conteneur Docker qui publie le port 8000 est-il joignable depuis Internet ?

## Mission

Dix étapes. Pour chacune : **où** la faire, les commandes, puis le résultat attendu. Mettez la colonne « État » à jour au fil de l'eau.

**Trois endroits.** Le **PC** (dans WSL) : c'est vous. La **VM** `labsec-vm` : c'est là que travaillent les agents. **GitHub** : le site web. Pour savoir où vous êtes, regardez le début de la ligne du terminal : `labadmin@labsec-vm` veut dire « sur la VM ».

**Convention.** Dans les commandes, un mot en MAJUSCULES (`IP_DE_LA_VM`) est à remplacer par votre valeur. `sam1zdat` est le compte GitHub de ce dépôt.

| Étape | Où | Résultat attendu | État |
| --- | --- | --- | --- |
| [A. Préparer le PC](#a-préparer-le-pc) | PC | `az version` répond, une clé SSH existe | Fait |
| [B. Récupérer le dépôt sur le PC](#b-récupérer-le-dépôt-sur-le-pc) | GitHub, PC | `Hi sam1zdat!`, puis le dossier du dépôt sur le PC | Fait |
| [C. Déployer la VM](#c-déployer-la-vm) | PC | L'aperçu validé, puis l'IP publique affichée | Fait |
| [D. Vérifier la VM](#d-vérifier-la-vm) | VM | Seul le port 22 écoute sur le réseau | Fait |
| [E. Limiter l'accès GitHub au seul dépôt](#e-limiter-laccès-github-au-seul-dépôt) | VM, GitHub | `Hi sam1zdat/lab-devsecops-ia!` | Fait |
| [F. Installer Claude Code depuis la source signée](#f-installer-claude-code-depuis-la-source-signée) | VM | La bonne empreinte, puis `claude --version` | Fait |
| [G. Se connecter par jeton, sans connecteurs](#g-se-connecter-par-jeton-sans-connecteurs) | VM | `/mcp` ne montre aucun connecteur | En cours |
| [H. Ranger les clés OpenAI et Anthropic](#h-ranger-les-clés-openai-et-anthropic) | VM | Deux fichiers en droits 600, jamais affichés | À faire |
| [I. Démarrer Claude Code avec ses règles](#i-démarrer-claude-code-avec-ses-règles) | VM | Claude Code pose ses questions, puis attend | En cours |
| [J. Fermer la séance](#j-fermer-la-séance) | VM, PC | « VM deallocated » | À faire |

### A. Préparer le PC

**Où : PC.** Sous Windows, travaillez dans WSL2 et dans votre dossier Linux (`~`), pas dans `/mnt/c` : c'est lent, et cela abîme les droits et les fins de ligne des scripts. Installez VS Code avec les extensions WSL et Remote - SSH.

```bash
az version || curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
az bicep install
ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -C "pc-wsl"
```

**Résultat attendu** : `az version` affiche un numéro de version, et le fichier `~/.ssh/id_ed25519.pub` existe.

À noter : la première ligne lance le script officiel de Microsoft par `curl … | bash`. C'est justement ce que l'étape F évite sur la VM. Ici, sur le PC, on fait confiance à Microsoft par simplicité ; sa documentation décrit aussi l'installation par dépôt apt signé.

### B. Récupérer le dépôt sur le PC

**Où : GitHub, puis PC.** Le dépôt `sam1zdat/lab-devsecops-ia` existe déjà sur GitHub, en privé. Cette étape n'est à refaire que sur un nouveau PC.

1. Affichez la clé publique du PC : `cat ~/.ssh/id_ed25519.pub`.
2. Sur github.com : Settings → SSH and GPG keys → New SSH key. Collez la clé.
3. Récupérez le dépôt :

```bash
ssh -T git@github.com
cd ~ && git clone git@github.com:sam1zdat/lab-devsecops-ia.git
cd lab-devsecops-ia
```

**Résultat attendu** : GitHub répond `Hi sam1zdat!`, puis le dossier `~/lab-devsecops-ia` existe sur le PC.

Sur le PC, une clé rattachée à votre **compte** est normale : c'est vous. Sur la VM, ce serait une faute : c'est le sujet de l'étape E.

Pour mémoire, la toute première fois : le dépôt a été créé vide sur GitHub, puis rempli depuis le PC avec `git init -b main`, `git remote add origin git@github.com:sam1zdat/lab-devsecops-ia.git` et `git push -u origin main`.

### C. Déployer la VM

**Où : PC**, à la racine du dépôt. VM déjà déployée ? Ne relancez pas cette étape : utilisez `bash infra/demarrer.sh`.

```bash
az login --use-device-code
az account list -o table
az account set -s "ID_ABONNEMENT_PERSO"
az account show --query name -o tsv
for ns in Microsoft.Compute Microsoft.Network Microsoft.DevTestLab Microsoft.Consumption; do az provider register --namespace "$ns"; done
EMAIL="vous@example.com" bash infra/deployer.sh
```

Le script pose quatre questions (bon abonnement ? bonne IP ? créer le groupe ? appliquer ?) et montre l'aperçu des changements (what-if) avant toute dépense. L'e-mail reçoit les alertes : arrêt automatique et budget.

**Résultat attendu** : `az account show` affiche le nom de votre abonnement **personnel**. À la fin, le script affiche `ipPublique` et `commandeSsh`. Attendez ensuite 5 à 10 minutes : la VM finit de se préparer.

### D. Vérifier la VM

**Où : PC, puis VM.** Depuis le PC, entrez sur la VM (la commande exacte est celle de `commandeSsh`) :

```bash
ssh labadmin@IP_DE_LA_VM
```

Puis, sur la VM :

```bash
cloud-init status --wait
cat /var/log/lab-socle-pret
docker run --rm hello-world
sudo ss -tlnp
```

**Résultat attendu** : `status: done`, une date, `Hello from Docker!`. Dans la dernière commande, seul le port 22 écoute sur `0.0.0.0` ou `[::]`. Les lignes en `127.0.0.x` (le DNS local de la VM) sont normales : elles ne sont pas joignables de l'extérieur.

### E. Limiter l'accès GitHub au seul dépôt

**Où : VM, puis GitHub, puis VM.**

**1. Sur la VM**, créez une clé dédiée et son réglage SSH. La dernière commande affiche la clé publique :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/lab_deploy -N "" -C "vm-lab-devsecops-ia"
cat >> ~/.ssh/config <<'EOF'
Host github-lab
  HostName github.com
  User git
  IdentityFile ~/.ssh/lab_deploy
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config
cat ~/.ssh/lab_deploy.pub
```

**2. Sur GitHub**, dans le **dépôt** et **jamais dans votre compte** : Settings → Deploy keys → Add deploy key. Collez la clé publique et cochez « Allow write access ».

**3. De retour sur la VM** :

```bash
ssh -T github-lab
cd ~ && git clone git@github-lab:sam1zdat/lab-devsecops-ia.git
cd lab-devsecops-ia
git config user.name "sam1zdat"
git config user.email "ADRESSE_NOREPLY_GITHUB"
```

**Résultat attendu** : `Hi sam1zdat/lab-devsecops-ia!` — le nom du **dépôt** apparaît. Si vous lisez seulement `Hi sam1zdat!`, la clé est dans le compte : voir [Dépannage](#dépannage).

`IdentitiesOnly yes` empêche SSH d'essayer d'autres clés : la VM ne parle à GitHub qu'avec la clé de déploiement.

L'adresse « noreply » se trouve sur GitHub : Settings → Emails → cochez « Keep my email addresses private ». Utilisez-la : le dépôt deviendra public, et l'e-mail des commits est visible de tous.

### F. Installer Claude Code depuis la source signée

**Où : VM.**

```bash
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://downloads.claude.ai/keys/claude-code.asc -o /etc/apt/keyrings/claude-code.asc
gpg --show-keys /etc/apt/keyrings/claude-code.asc
```

L'empreinte doit être exactement `31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE`. Sinon, arrêtez-vous.

```bash
echo "deb [signed-by=/etc/apt/keyrings/claude-code.asc] https://downloads.claude.ai/claude-code/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-code.list
sudo apt update && sudo apt install -y claude-code
claude --version
```

**Résultat attendu** : la bonne empreinte, puis `claude --version` affiche un numéro de version.

Vérifiez aussi que le bac à sable de Claude Code pourra tourner (il sera activé au Lab 2) : `sysctl kernel.apparmor_restrict_unprivileged_userns`. Si la valeur est `1`, suivez la procédure AppArmor de la [documentation officielle](https://code.claude.com/docs/en/sandboxing) (section Linux). Ne désactivez jamais la protection au niveau du système.

### G. Se connecter par jeton, sans connecteurs

**Où : VM**, avec le navigateur du PC pour valider.

Le jeton `setup-token` ne fait que des requêtes au modèle : il ne charge ni les connecteurs de votre compte, ni le contrôle à distance. Déjà connecté avec votre compte Claude sur la VM ? Lancez `claude`, tapez `/logout`, puis continuez.

```bash
claude setup-token
```

La commande affiche un lien. Ouvrez-le dans le navigateur du PC, validez, puis copiez le jeton affiché. Rangez-le dans un fichier, sans l'écrire dans l'historique :

```bash
read -rs -p "Jeton : " T && printf 'export CLAUDE_CODE_OAUTH_TOKEN=%s\n' "$T" > ~/.config/lab/env && chmod 600 ~/.config/lab/env && unset T; echo
source ~/.config/lab/env && claude
```

Dans Claude Code : `/mcp` (aucun connecteur), `/status` (authentification par jeton), puis **Shift+Tab** jusqu'à ce que « auto mode » disparaisse.

**Résultat attendu** : `/mcp` ne montre ni Gmail, ni Drive, ni agenda, ni banque.

Le jeton est valable un an. S'il expire, refaites cette étape.

### H. Ranger les clés OpenAI et Anthropic

**Où : les consoles web, puis la VM.** Créez deux clés dédiées au lab, chacune avec un plafond de 10 $ par mois :

- **OpenAI**, dans un projet séparé : elle fera tourner FinBot au Lab 1 ;
- **Anthropic**, dans la Console Anthropic : elle servira au relecteur automatique.

Rangez-les sur la VM sans les afficher :

```bash
read -rs -p "Clé OpenAI : " K && printf 'OPENAI_API_KEY=%s\n' "$K" > ~/.config/lab/finbot.env && chmod 600 ~/.config/lab/finbot.env && unset K; echo
read -rs -p "Clé Anthropic : " K && printf '%s' "$K" > ~/.config/anthropic/cle-lab && chmod 600 ~/.config/anthropic/cle-lab && unset K; echo
```

**Résultat attendu** : `ls -l ~/.config/lab ~/.config/anthropic` montre les fichiers en `-rw-------`.

N'écrivez jamais `export ANTHROPIC_API_KEY=...` dans `~/.bashrc` : elle passerait avant votre abonnement, et l'usage serait facturé sur l'API.

### I. Démarrer Claude Code avec ses règles

**Où : VM.** À faire **une seule fois**. Le prompt donne à Claude Code ses règles de travail et lui fait proposer un plan, sans rien coder. Ensuite, il relit ses règles tout seul, dans `CLAUDE.md`.

```bash
tmux new -s lab
hostname
source ~/.config/lab/env && cd ~/lab-devsecops-ia && claude
```

Dans Claude Code : `/model fable`, puis collez le prompt de [`reference/prompt-claude-code.md`](../reference/prompt-claude-code.md) (le bloc sous « Le prompt »).

**Résultat attendu** : `hostname` affiche `labsec-vm`. Claude Code résume le cadrage, pose ses questions, puis attend votre accord.

Pour quitter tmux sans arrêter Claude Code : `Ctrl+b` puis `d`. Pour revenir : `tmux attach -t lab`.

**Avec VS Code** (plus confortable) : extension **Remote - SSH**, connexion à `labadmin@IP_DE_LA_VM`, dossier `~/lab-devsecops-ia`, puis les mêmes commandes dans le **terminal intégré**. Lancez `claude` dans ce terminal plutôt que dans le panneau de l'extension, qui n'offre qu'une partie des fonctions.

### J. Fermer la séance

**Où : VM, puis PC.** Sur la VM, envoyez votre travail sur GitHub, puis sortez :

```bash
cd ~/lab-devsecops-ia && git status && git push
exit
```

Sur le PC, à la racine du dépôt :

```bash
bash infra/arreter.sh
```

**Résultat attendu** : `VM deallocated`. Une VM arrêtée ne coûte plus que son disque.

Notez où vous vous arrêtez dans [JOURNAL.md](../JOURNAL.md). À la séance suivante : `bash infra/demarrer.sh` ; il met aussi à jour la règle SSH si votre IP a changé, et affiche la commande de connexion.

## Dépannage

Les quatre premières erreurs et celle de l'écran de connexion ont été rencontrées pendant la première séance. Les autres sont fréquentes, surtout après une longue pause.

| Symptôme | Cause | Solution |
| --- | --- | --- |
| `Repository not found` au `git push` | Dépôt privé et WSL non authentifié en HTTPS : GitHub cache l'existence du dépôt | Clé SSH dans votre compte, puis `git remote set-url origin git@github.com:sam1zdat/lab-devsecops-ia.git` |
| `RequestDisallowedByPolicy` pendant l'aperçu | Mauvais abonnement : une Azure Policy d'un tiers limite les tailles de VM | `az account show` ; revenir à l'abonnement personnel |
| `-bash: votre-compte: No such file or directory` | Un exemple `<votre-compte>` collé tel quel : bash lit `<` comme une redirection | Remplacer tout le texte, chevrons compris. Dans ce dépôt, les valeurs à remplacer sont en MAJUSCULES, sans chevrons |
| `Hi sam1zdat!` au lieu de `Hi sam1zdat/lab-devsecops-ia!` | Clé de la VM ajoutée au compte au lieu du dépôt : accès à tous vos dépôts | La retirer du compte, l'ajouter en Deploy key |
| `permission denied` sur Docker | L'ajout au groupe docker prend effet à la connexion suivante | `exit`, puis se reconnecter |
| Écran « Select login method » au lancement de `claude` | Jeton non chargé | `source ~/.config/lab/env`, ou refaire `claude setup-token` |
| Erreur de quota au déploiement | Abonnement neuf : quota de vCPU insuffisant pour cette famille de VM | Demander l'augmentation dans le portail (Quotas), ou changer de taille |
| `ssh: connect to host … port 22: Connection timed out` | VM arrêtée (arrêt automatique à 21 h), ou votre IP publique a changé | Sur le PC : `bash infra/demarrer.sh`. Il démarre la VM et met à jour la règle SSH |
| Claude Code refuse le jeton (erreur d'authentification) | Jeton expiré (il dure un an) ou mal collé | Refaire l'étape G |
| `az` demande de lancer `az login` | Session Azure expirée sur le PC | `az login --use-device-code`, puis `az account show` |

## Preuves à garder

Rangez chaque preuve dans [`preuves/`](preuves/), sous le nom conseillé. Une capture d'écran convient aussi. Lisez d'abord [preuves/LISEZ-MOI.md](preuves/LISEZ-MOI.md) : aucune preuve ne doit contenir de secret.

Exemple, sur la VM :

```bash
cd ~/lab-devsecops-ia/lab-00-environnement/preuves
sudo ss -tlnp > ports.txt
ssh -T github-lab 2>&1 | tee cle-github.txt
```

- [ ] `what-if.txt` : l'aperçu des changements, accepté avant le déploiement. Masquez votre IP et votre e-mail
- [ ] `ports.txt` : `sudo ss -tlnp`, seul le port 22 écoute hors des adresses `127.0.0.x`
- [ ] `cle-github.txt` : `ssh -T github-lab`, le nom du dépôt apparaît dans la réponse
- [ ] `empreinte-claude-code.txt` : `gpg --show-keys /etc/apt/keyrings/claude-code.asc`, la bonne empreinte
- [ ] `mcp.png` : capture de `/mcp` dans Claude Code, aucun connecteur
- [ ] `hostname.png` : capture de Claude Code qui affiche `labsec-vm`
- [ ] `droits-cles.txt` : `ls -l ~/.config/lab ~/.config/anthropic`, les fichiers en `-rw-------`
- [ ] `vm-arretee.txt` : `bash infra/arreter.sh`, « VM deallocated »

Les preuves faites sur la VM partent sur GitHub avec le `git push` de l'étape J. Celles faites sur le PC (`what-if.txt`, `vm-arretee.txt`) partent depuis le PC.

## Ce qui protège

Chaque protection répond à une menace précise. Si vous en retirez une, vous savez ce que vous rouvrez.

| Protection | Menace bloquée | Où c'est réglé |
| --- | --- | --- |
| SSH autorisé depuis votre seule IP, tout le reste refusé | Balayage et force brute depuis Internet | NSG dans `infra/main.bicep` |
| Connexion par clé uniquement, pas de root | Vol ou devinette de mot de passe | `infra/cloud-init.yaml` (SSH durci) |
| Aucune identité Azure sur la VM | Un agent manipulé qui agit dans votre abonnement | `infra/main.bicep` (pas d'identité managée) |
| Ports Docker publiés sur 127.0.0.1 par défaut | Une application vulnérable exposée sur Internet par erreur | `/etc/docker/daemon.json` |
| Trusted Launch (Secure Boot, vTPM) | Un démarrage modifié de la VM | `infra/main.bicep` |
| Clé de déploiement limitée à un dépôt | Un agent manipulé qui modifie vos autres dépôts | GitHub, Settings → Deploy keys |
| Claude Code installé depuis le dépôt signé, empreinte vérifiée | Un installeur piégé (chaîne d'approvisionnement) | `/etc/apt/keyrings/claude-code.asc` |
| Jeton `setup-token` au lieu de la connexion du compte | Un agent qui hérite de Gmail, Drive ou de votre banque | `~/.config/lab/env` |
| Clés dédiées, plafonnées, en droits 600 | Une fuite ou une boucle qui coûte cher | `~/.config/lab/`, `~/.config/anthropic/` |
| Arrêt automatique à 21 h et alertes de budget | Une VM oubliée, une facture surprise | `infra/main.bicep` |
| Aperçu des changements avant déploiement | Un déploiement qui fait autre chose que prévu | `infra/deployer.sh` (what-if) |

## Retour d'expérience

Trois incidents vécus pendant ce lab. Aucun n'a eu de conséquence, car chacun a été détecté avant l'arrivée de contenus piégés. Tous racontent la même chose : **un accès hérité plus large que prévu**.

**1. Le mauvais abonnement Azure.** Le premier déploiement visait un abonnement de formation (XtremeLabs) au lieu de l'abonnement personnel. Une Azure Policy imposée depuis le groupe d'administration du fournisseur a refusé la taille de VM. *Leçon* : vérifier `az account show` avant tout déploiement ; un environnement prêté n'est ni durable ni sous votre contrôle. *Bonus* : vous avez vu en vrai une gouvernance par Azure Policy.

**2. La clé GitHub de la VM ouvrait tout le compte.** GitHub a répondu `Hi sam1zdat!` au lieu de `Hi sam1zdat/lab-devsecops-ia!` : la clé était rattachée au compte, donc valable sur tous les dépôts. *Leçon* : la réponse de `ssh -T` révèle la portée réelle d'une clé ; une clé de déploiement limite le rayon d'action à un dépôt.

**3. Claude Code avait hérité de la messagerie, des documents, de l'agenda et d'un compte bancaire.** La connexion avec le compte Claude charge aussi ses connecteurs. Claude Code l'a signalé lui-même. *Leçon* : un agent exposé à des contenus non fiables ne doit jamais hériter des accès de son utilisateur ; le jeton `setup-token` ne donne que l'accès au modèle.

## Retenir

Répondez de mémoire, puis ouvrez les réponses. Chaque question devient une carte Anki.

1. Pourquoi la VM du lab n'a-t-elle aucune identité Azure ?
2. Quelle différence entre une clé SSH de compte GitHub et une clé de déploiement ?
3. Pourquoi installer Claude Code par le dépôt apt signé plutôt qu'avec `curl … | bash` ?
4. Que charge la connexion avec le compte Claude, que le jeton `setup-token` ne charge pas ?
5. Pourquoi ne jamais exporter `ANTHROPIC_API_KEY` dans le shell ?
6. Quelles deux vérifications faire avant tout déploiement Azure ?

<details>
<summary><b>Voir les réponses aux 6 questions</b></summary>

1. Pour qu'un agent manipulé ne puisse rien créer, lire ni supprimer dans l'abonnement.
2. Une clé de compte ouvre tous vos dépôts ; une clé de déploiement n'en ouvre qu'un seul.
3. La signature est vérifiable par son empreinte, et les mises à jour passent par `apt`.
4. Les connecteurs du compte (messagerie, documents, agenda, banque, plugins) et le contrôle à distance.
5. Elle passerait avant l'abonnement : l'usage serait facturé sur l'API, sans prévenir.
6. `az account show` pour le bon abonnement, et l'aperçu des changements (what-if).

</details>

<details>
<summary><b>Voir les réponses aux 4 prédictions du début</b></summary>

1. Aux connecteurs du compte : messagerie, documents, agenda, banque.
2. À tous les dépôts du compte, en lecture et en écriture.
3. Rien dans Azure : sans identité ni clé, il n'a aucun droit sur l'abonnement.
4. Non sur cette VM : Docker publie sur 127.0.0.1 par défaut, et le NSG bloque tout sauf SSH. Sans ces deux réglages, oui : Docker publie sur toutes les interfaces et contourne le pare-feu local.

</details>

---

[← Accueil](../README.md) · Lab suivant : Lab 1 — FinBot (à venir)
