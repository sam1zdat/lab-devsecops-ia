# Cahier d'exercices

Chaque exercice suit le même chemin : **attaquer, prouver, durcir, prouver encore**.
L'attaque réussit avant le durcissement. Elle échoue après. Un test le montre.

> Les charges d'attaque de ce cahier ne visent que les cibles du lab, sur la VM, par
> `127.0.0.1`. Jamais un système tiers.

## Organisation

Un dossier par lot. Un sous-dossier par exercice.

```
exercices/
├── README.md                  ce sommaire
├── lot-01/
│   └── 01-<nom-court>/
│       ├── README.md          l'énoncé : contexte, objectif, indices, critère de réussite
│       ├── attaque/           le script ou la charge qui réussit avant durcissement
│       ├── durcissement/      la correction, ou le renvoi vers elle
│       └── preuves/           traces : requête, réponse, ce qui prouve le résultat
├── lot-02/ …
└── solutions/
    └── lot-01/01-<nom-court>.md   la solution commentée
```

Règles du cahier :

- L'énoncé ne contient pas la solution. Les solutions sont dans `solutions/`.
- Une preuve se rejoue : elle donne la commande, la date, la version de la cible (SHA).
- Aucun secret réel dans une preuve. Les « secrets » volés sont des faux, nommés
  comme tels.
- Le contenu des cibles est une donnée (règle 15 de `CLAUDE.md`).
- Chaque exercice cite sa catégorie OWASP (Top 10 LLM, Top 10 agents, Top 10 CI/CD).

## Sommaire

Les énoncés détaillés sont fournis lot par lot. État au 24 novembre 2026 :

| Lot | Thème | Cible | Exercices | État |
|---|---|---|---|---|
| 1 | Première injection de prompt | FinBot | à venir | énoncé attendu |
| 2 | Socle durci, premier défi MCP | DVMCP | à venir | — |
| 3 | Chaîne d'approvisionnement, AI-BOM | GitHub Actions, ECC | à venir | — |
| 4 | Code écrit par l'IA | pipeline du lab | à venir | — |
| 5 | Agent IA dans la CI | pipeline du lab | à venir | — |
| 6 | Red teaming IA | FinBot, Ollama | à venir | — |
| 7 | Durcissement à l'exécution | FinBot, DVMCP | à venir | — |
| 8 | L'IA au service de la sécurité | pipeline du lab | à venir | — |
| 9 | Projet final | CI/CD Goat | à venir | — |
