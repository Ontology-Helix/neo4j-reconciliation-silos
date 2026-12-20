// Chargement du module E-commerce. Copier data/*.csv dans le dossier import/ de l'instance Neo4j.
// Chaque fait garde sa provenance : (nœud)-[:PROVIENT_DE]->(:SourceEco {nom: fichier}), et les relations portent source + ligne.
// Un second passage ne duplique rien (MERGE sur les clés contraintes).

UNWIND ['clients.csv','niveaux.csv','fournisseurs.csv','produits.csv','canaux.csv','offres.csv','offre_niveaux.csv','offre_canaux.csv','achats.csv','consultations.csv'] AS f
MERGE (:SourceEco {nom: f});

LOAD CSV WITH HEADERS FROM 'file:///niveaux.csv' AS l
MATCH (s:SourceEco {nom:'niveaux.csv'})
MERGE (v:NiveauFidelite {niveau_id: l.niveau_id}) SET v.libelle = l.libelle, v.rang = toInteger(l.rang)
MERGE (v)-[:PROVIENT_DE]->(s);

LOAD CSV WITH HEADERS FROM 'file:///clients.csv' AS l
MATCH (s:SourceEco {nom:'clients.csv'})
MATCH (v:NiveauFidelite {niveau_id: l.niveau_id})
MERGE (c:Client {client_id: l.client_id}) SET c.nom = l.nom, c.statut = l.statut   // statut commercial (VIP/Premium/Standard)
MERGE (c)-[:PROVIENT_DE]->(s)
MERGE (c)-[r:A_NIVEAU]->(v) SET r.source = 'clients.csv';                           // niveau de fidélité : attribut distinct

LOAD CSV WITH HEADERS FROM 'file:///fournisseurs.csv' AS l
MATCH (s:SourceEco {nom:'fournisseurs.csv'})
MERGE (f:Fournisseur {fournisseur_id: l.fournisseur_id}) SET f.nom = l.nom, f.pays = l.pays
MERGE (f)-[:PROVIENT_DE]->(s);

LOAD CSV WITH HEADERS FROM 'file:///produits.csv' AS l
MATCH (s:SourceEco {nom:'produits.csv'})
MATCH (f:Fournisseur {fournisseur_id: l.fournisseur_id})
MERGE (p:Produit {produit_id: l.produit_id}) SET p.nom = l.nom, p.prix_eur = toFloat(l.prix_eur)
MERGE (k:Categorie {nom: l.categorie})
MERGE (p)-[:DANS_CATEGORIE]->(k)
MERGE (f)-[r:FOURNIT]->(p) SET r.source = 'produits.csv'
MERGE (p)-[:PROVIENT_DE]->(s);

LOAD CSV WITH HEADERS FROM 'file:///canaux.csv' AS l
MATCH (s:SourceEco {nom:'canaux.csv'})
MERGE (n:Canal {canal_id: l.canal_id}) SET n.libelle = l.libelle
MERGE (n)-[:PROVIENT_DE]->(s);

LOAD CSV WITH HEADERS FROM 'file:///offres.csv' AS l
MATCH (s:SourceEco {nom:'offres.csv'})
MERGE (o:Offre {offre_id: l.offre_id}) SET o.libelle = l.libelle, o.remise_pct = toInteger(l.remise_pct)
MERGE (o)-[:PROVIENT_DE]->(s);

LOAD CSV WITH HEADERS FROM 'file:///offre_niveaux.csv' AS l
MATCH (o:Offre {offre_id: l.offre_id}), (v:NiveauFidelite {niveau_id: l.niveau_id})
MERGE (o)-[r:RESERVEE_AU_NIVEAU]->(v) SET r.source = 'offre_niveaux.csv';

LOAD CSV WITH HEADERS FROM 'file:///offre_canaux.csv' AS l
MATCH (o:Offre {offre_id: l.offre_id}), (n:Canal {canal_id: l.canal_id})
MERGE (o)-[r:VALABLE_SUR_CANAL]->(n) SET r.source = 'offre_canaux.csv';

// Achats : la commande regroupe les lignes (base du co-achat). Une ligne d'achat = une relation ACHETE.
LOAD CSV WITH HEADERS FROM 'file:///achats.csv' AS l
MATCH (c:Client {client_id: l.client_id}), (p:Produit {produit_id: l.produit_id}), (n:Canal {canal_id: l.canal_id})
MERGE (m:CommandeEco {commande_id: l.commande_id}) SET m.date = date(l.date_achat)
MERGE (c)-[:A_PASSE]->(m)
MERGE (m)-[:VIA]->(n)
MERGE (m)-[a:CONTIENT {achat_id: l.achat_id}]->(p) SET a.quantite = toInteger(l.quantite), a.source = 'achats.csv';

LOAD CSV WITH HEADERS FROM 'file:///consultations.csv' AS l
MATCH (c:Client {client_id: l.client_id}), (p:Produit {produit_id: l.produit_id}), (n:Canal {canal_id: l.canal_id})
MERGE (c)-[v:A_CONSULTE {consultation_id: l.consultation_id}]->(p)
  SET v.date = date(l.date_consultation), v.canal_id = n.canal_id, v.source = 'consultations.csv';
