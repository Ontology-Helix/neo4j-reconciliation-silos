# E-commerce : recommandations de produits

Brique réutilisable pour des démonstrations E-commerce : un petit graphe client / produit / canal / offre, et quatre familles de recommandations en Cypher.

## Modèle

```
(:Client {client_id, nom, statut})-[:A_NIVEAU]->(:NiveauFidelite {libelle, rang})
(:Client)-[:A_PASSE]->(:CommandeEco {date})-[:VIA]->(:Canal)
(:CommandeEco)-[:CONTIENT {achat_id, quantite}]->(:Produit {nom, prix_eur})
(:Client)-[:A_CONSULTE {consultation_id, date, canal_id}]->(:Produit)
(:Produit)-[:DANS_CATEGORIE]->(:Categorie)
(:Fournisseur {nom, pays})-[:FOURNIT]->(:Produit)
(:Offre {libelle, remise_pct})-[:RESERVEE_AU_NIVEAU]->(:NiveauFidelite)
(:Offre)-[:VALABLE_SUR_CANAL]->(:Canal)
(tout nœud de données)-[:PROVIENT_DE]->(:SourceEco {nom: fichier CSV})
```

Les relations portent aussi `source` (fichier d'origine). Les étiquettes `CommandeEco` et `SourceEco` évitent toute collision avec les autres modules du dépôt.

## Statut et niveau de fidélité : deux attributs distincts

Le **statut** (`VIP`, `Premium`, `Standard`) est le segment commercial. Le **niveau de fidélité** (`Bronze` < `Silver` < `Gold` < `Platinum`) est un nœud relié par `A_NIVEAU`. L'association de la démonstration est posée dans `data/clients.csv` :

| Client | Statut | Niveau |
|---|---|---|
| Marie Dupont | VIP | Platinum |
| Sophie Martin | Premium | Gold |
| Lucas Bernard | Standard | Silver |
| David Moreau | Standard | Bronze |

Deux clients de même statut (Standard) ont des niveaux différents : les deux notions ne se confondent pas.

## Démarrer

1. Générer les CSV : `python3 data/generer_csv.py data` (graine fixe, résultat identique à chaque exécution).
2. Copier `data/*.csv` dans le dossier `import/` de l'instance Neo4j (mot de passe dans `.env`, jamais versionné).
3. Exécuter dans l'ordre `cypher/01_contraintes.cypher`, `02_chargement.cypher`, `03_recommandations.cypher`.
4. Épreuve sans Neo4j : `python3 test_donnees.py` (régénération à l'identique, clés étrangères, unicité).

## Ce que démontre chaque requête (`03_recommandations.cypher`)

| Requête | Démonstration |
|---|---|
| 1. Achetés ensemble | Co-achat : produits des mêmes commandes qu'un produit donné, classés par nombre de commandes communes |
| 2. Clients semblables | Filtrage collaboratif en Cypher pur : similarité de Jaccard sur les produits achetés |
| 2 bis. Produits recommandés | Produits des clients semblables que le client n'a pas encore, pondérés par la similarité |
| 3. Offre applicable | Une offre s'applique si le niveau du client ET le canal la autorisent |
| 3 bis. Matrice | Toutes les combinaisons client x canal, avec la liste (éventuellement vide) des offres |
| 4. Prix après remise | Prix remisé de 15 %, arrondi au centime, calculé en Cypher, déterministe |
| 5. PROFILE | Plan d'exécution : recherche par index d'unicité, puis expansion |
| Optionnel | Variante GDS (`nodeSimilarity`), en commentaire, si la bibliothèque est présente |

Chaque fait chargé garde sa provenance (`PROVIENT_DE`, `source`) ; le chargement est rejouable sans doublon.
