// Recommandations E-commerce. Exécuter après 01 et 02. Paramètres par défaut en tête de chaque requête.

// 1. « Achetés ensemble » (co-achat) : produits présents dans les mêmes commandes que le produit choisi.
MATCH (p:Produit {nom:'Chaussure Running Pro'})<-[:CONTIENT]-(m:CommandeEco)-[:CONTIENT]->(autre:Produit)
WHERE autre <> p
RETURN autre.nom AS produit, count(DISTINCT m) AS commandes_communes
ORDER BY commandes_communes DESC, produit;

// 2. « Clients semblables » (filtrage collaboratif en Cypher pur) : similarité de Jaccard sur les produits achetés.
MATCH (c:Client {nom:'Lucas Bernard'})-[:A_PASSE]->(:CommandeEco)-[:CONTIENT]->(p:Produit)
WITH c, collect(DISTINCT p) AS miens
MATCH (v:Client)-[:A_PASSE]->(:CommandeEco)-[:CONTIENT]->(q:Produit) WHERE v <> c
WITH c, miens, v, collect(DISTINCT q) AS siens
WITH c, miens, v, siens, [x IN miens WHERE x IN siens] AS communs
WITH c, miens, v, siens, size(communs) AS inter, size(miens) + size(siens) - size(communs) AS union_
RETURN v.nom AS client_semblable, inter AS produits_communs, round(toFloat(inter) / union_, 3) AS jaccard
ORDER BY jaccard DESC, client_semblable;

// 2 bis. Produits recommandés : achetés par les clients semblables, pas encore par le client, pondérés par la similarité.
MATCH (c:Client {nom:'Lucas Bernard'})-[:A_PASSE]->(:CommandeEco)-[:CONTIENT]->(p:Produit)
WITH c, collect(DISTINCT p) AS miens
MATCH (v:Client)-[:A_PASSE]->(:CommandeEco)-[:CONTIENT]->(q:Produit) WHERE v <> c
WITH c, miens, v, collect(DISTINCT q) AS siens
WITH c, miens, v, siens, size([x IN miens WHERE x IN siens]) AS inter, size(miens) + size(siens) - size([x IN miens WHERE x IN siens]) AS union_
WHERE inter > 0
UNWIND [x IN siens WHERE NOT x IN miens] AS reco
RETURN reco.nom AS produit_recommande, round(sum(toFloat(inter) / union_), 3) AS score, collect(v.nom) AS grace_a
ORDER BY score DESC, produit_recommande;

// 3. Offre applicable selon le niveau de fidélité ET le canal (les deux conditions doivent être satisfaites).
MATCH (c:Client {nom:'Marie Dupont'})-[:A_NIVEAU]->(v:NiveauFidelite)
MATCH (n:Canal {libelle:'Application Mobile'})
MATCH (o:Offre)-[:RESERVEE_AU_NIVEAU]->(v), (o)-[:VALABLE_SUR_CANAL]->(n)
RETURN c.nom AS client, c.statut AS statut, v.libelle AS niveau, n.libelle AS canal, o.libelle AS offre;

// 3 bis. Matrice complète client x canal x offre applicable (vide = aucune offre).
MATCH (c:Client)-[:A_NIVEAU]->(v:NiveauFidelite), (n:Canal)
OPTIONAL MATCH (o:Offre)-[:RESERVEE_AU_NIVEAU]->(v) WHERE (o)-[:VALABLE_SUR_CANAL]->(n)
RETURN c.nom AS client, v.libelle AS niveau, v.rang AS rang, n.libelle AS canal, collect(o.libelle) AS offres
ORDER BY rang DESC, client, canal;

// 4. Prix après remise -15 % (offre « Fidélité Hiver -15% »), arrondi au centime, déterministe.
MATCH (o:Offre {libelle:'Fidélité Hiver -15%'})
MATCH (p:Produit)
RETURN p.nom AS produit, p.prix_eur AS prix, o.remise_pct AS remise_pct,
       round(p.prix_eur * (100 - o.remise_pct)) / 100.0 AS prix_apres_remise
ORDER BY p.prix_eur DESC;

// 5. Plan d'exécution : le co-achat s'appuie sur les contraintes d'unicité (NodeUniqueIndexSeek attendu).
PROFILE MATCH (p:Produit {produit_id:'PRO-1'})<-[:CONTIENT]-(m:CommandeEco)-[:CONTIENT]->(autre:Produit)
WHERE autre <> p
RETURN autre.nom, count(DISTINCT m) AS commandes_communes ORDER BY commandes_communes DESC;

// ---- OPTIONNEL : variante GDS (uniquement si la bibliothèque Graph Data Science est installée) ----
// Projection Client -> Produit dérivée des commandes, puis similarité de nœuds (équivalent de la requête 2).
// CALL {
//   MATCH (c:Client)-[:A_PASSE]->(:CommandeEco)-[:CONTIENT]->(p:Produit)
//   WITH gds.graph.project('eco', c, p) AS g RETURN g.graphName AS graphe
// }
// CALL gds.nodeSimilarity.stream('eco') YIELD node1, node2, similarity
// RETURN gds.util.asNode(node1).nom AS client, gds.util.asNode(node2).nom AS semblable, similarity
// ORDER BY similarity DESC;
// CALL gds.graph.drop('eco');
