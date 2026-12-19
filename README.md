# neo4j-reconciliation-silos

Démonstrateur de formation : réconcilier trois silos (CRM, ERP, service après-vente) dans un graphe Neo4j.

- Chargement par `LOAD CSV`, fusion par `MERGE` avec la provenance de chaque fait.
- Contraintes d'unicité, index, plans `EXPLAIN` et `PROFILE`.
- Données entièrement inventées pour l'exercice : aucune donnée réelle.

## Démarrer

1. Copier `.env.example` en `.env` et renseigner le mot de passe de l'instance Neo4j locale.
2. Le fichier `.env` n'est jamais versionné.
