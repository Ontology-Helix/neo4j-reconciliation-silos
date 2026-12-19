// Contraintes d'unicité : posées AVANT tout chargement, pour que MERGE s'appuie sur un index.
CREATE CONSTRAINT client_email IF NOT EXISTS FOR (c:Client) REQUIRE c.email_norm IS UNIQUE;
CREATE CONSTRAINT commande_id IF NOT EXISTS FOR (o:Commande) REQUIRE o.commande_id IS UNIQUE;
CREATE CONSTRAINT ticket_id IF NOT EXISTS FOR (t:Ticket) REQUIRE t.ticket_id IS UNIQUE;
CREATE CONSTRAINT source_nom IF NOT EXISTS FOR (s:Source) REQUIRE s.nom IS UNIQUE;
