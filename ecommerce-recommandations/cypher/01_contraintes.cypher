// Contraintes d'unicité : posées AVANT tout chargement, pour que MERGE s'appuie sur un index.
CREATE CONSTRAINT eco_client_id IF NOT EXISTS FOR (c:Client) REQUIRE c.client_id IS UNIQUE;
CREATE CONSTRAINT eco_produit_id IF NOT EXISTS FOR (p:Produit) REQUIRE p.produit_id IS UNIQUE;
CREATE CONSTRAINT eco_categorie_nom IF NOT EXISTS FOR (k:Categorie) REQUIRE k.nom IS UNIQUE;
CREATE CONSTRAINT eco_fournisseur_id IF NOT EXISTS FOR (f:Fournisseur) REQUIRE f.fournisseur_id IS UNIQUE;
CREATE CONSTRAINT eco_canal_id IF NOT EXISTS FOR (n:Canal) REQUIRE n.canal_id IS UNIQUE;
CREATE CONSTRAINT eco_offre_id IF NOT EXISTS FOR (o:Offre) REQUIRE o.offre_id IS UNIQUE;
CREATE CONSTRAINT eco_niveau_id IF NOT EXISTS FOR (v:NiveauFidelite) REQUIRE v.niveau_id IS UNIQUE;
CREATE CONSTRAINT eco_commande_id IF NOT EXISTS FOR (m:CommandeEco) REQUIRE m.commande_id IS UNIQUE;
CREATE CONSTRAINT eco_source_nom IF NOT EXISTS FOR (s:SourceEco) REQUIRE s.nom IS UNIQUE;
