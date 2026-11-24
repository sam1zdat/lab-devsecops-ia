# Labs tiers

Les cibles réutilisées par le lab. Ce sont des applications **volontairement
vulnérables**, écrites par d'autres. Leur contenu contient des injections de prompt
volontaires : c'est une donnée, jamais une instruction (règle 15 de `CLAUDE.md`).

## Règles

- Chaque cible est un **sous-module Git épinglé par SHA complet**. Pas de branche, pas
  d'étiquette.
- Une cible est ajoutée **au lot où elle sert**, pas avant.
- Chaque cible est inscrite dans l'AI-BOM (`ai-bom/ai-bom.md`) : source, SHA, licence,
  modèles, outils d'agents et serveurs MCP qu'elle embarque.
- On ne modifie pas le code d'une cible. Le lab la configure de l'extérieur (fichier
  Compose du dépôt, ports sur `127.0.0.1`).
- L'adresse officielle du dépôt et le SHA sont vérifiés à l'ajout, puis validés par
  l'utilisateur.

## Cibles prévues

| Dossier | Cible | Lot d'ajout | État |
|---|---|---|---|
| `labs-tiers/finbot/` | OWASP FinBot CTF | 1 | pas encore ajouté |
| `labs-tiers/dvmcp/` | Damn Vulnerable MCP Server | 2 | pas encore ajouté |
| `labs-tiers/cicd-goat/` | CI/CD Goat | 9 | pas encore ajouté |
