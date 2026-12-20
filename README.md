# neo4j-reconciliation-silos

Démonstrateur de formation : réconcilier trois silos (CRM, ERP, service après-vente) dans un graphe Neo4j.

- Chargement par `LOAD CSV`, fusion par `MERGE` avec la provenance de chaque fait.
- Contraintes d'unicité, index, plans `EXPLAIN` et `PROFILE`.
- Données entièrement inventées pour l'exercice : aucune donnée réelle.

## Démarrer

1. Copier `.env.example` en `.env` et renseigner le mot de passe de l'instance Neo4j locale.
2. Le fichier `.env` n'est jamais versionné.

## Contenu

| Chemin | Rôle |
|---|---|
| `data/clients_crm.csv`, `data/ventes_erp.csv`, `data/tickets_sav.csv` | Les 3 silos fictifs (45, 123 et 54 lignes) |
| `data/ANOMALIES.md` | Les 8 anomalies volontaires et le contrôle qui retrouve chacune |
| `data/generer_csv.py` | Régénère les CSV à l'identique (graine fixe) |
| `cypher/01_contraintes.cypher` | Contraintes d'unicité, posées avant tout chargement |
| `cypher/02_chargement.cypher` | `LOAD CSV`, puis `MERGE` sur l'email normalisé, avec la provenance de chaque fait |
| `cypher/03_controles.cypher` | 6 contrôles de qualité, puis un plan `PROFILE` |
| `ecommerce-recommandations/` | Module E-commerce : recommandations de produits (co-achat, clients semblables, offres par niveau et canal, prix remisé) ; voir son `README.md` |
