// Chargement des 3 silos. Copier data/*.csv dans le dossier import/ de l'instance Neo4j.
// Clé de réconciliation : l'email normalisé (trim + minuscules). Chaque fait garde sa provenance.
MERGE (:Source {nom:'CRM'}) MERGE (:Source {nom:'ERP'}) MERGE (:Source {nom:'SAV'});

LOAD CSV WITH HEADERS FROM 'file:///clients_crm.csv' AS l
WITH l, toLower(trim(l.email)) AS em
MATCH (s:Source {nom:'CRM'})
MERGE (c:Client {email_norm: em})
  ON CREATE SET c.nom = l.nom, c.segment = l.segment
SET c.ids_crm = coalesce(c.ids_crm, []) + l.client_id
MERGE (c)-[p:PROVIENT_DE {id_source: l.client_id}]->(s)
  SET p.email_brut = l.email, p.date_creation = date(l.date_creation);

LOAD CSV WITH HEADERS FROM 'file:///ventes_erp.csv' AS l
WITH l, toLower(trim(l.email_client)) AS em
MATCH (s:Source {nom:'ERP'})
MERGE (o:Commande {commande_id: l.commande_id})
  ON CREATE SET o.date = date(l.date_commande), o.montant_eur = toFloat(l.montant_eur), o.canal = l.canal
MERGE (o)-[:PROVIENT_DE]->(s)
MERGE (c:Client {email_norm: em})
  ON CREATE SET c.orphelin_crm = true
MERGE (c)-[:A_PASSE]->(o);

LOAD CSV WITH HEADERS FROM 'file:///tickets_sav.csv' AS l
MATCH (s:Source {nom:'SAV'})
MERGE (t:Ticket {ticket_id: l.ticket_id})
  ON CREATE SET t.date = date(l.date_ticket), t.motif = nullif(l.motif, ''), t.statut = l.statut, t.commande_ref = l.commande_id
MERGE (t)-[:PROVIENT_DE]->(s)
WITH t, l
OPTIONAL MATCH (o:Commande {commande_id: l.commande_id})
FOREACH (_ IN CASE WHEN o IS NULL THEN [] ELSE [1] END | MERGE (t)-[:CONCERNE]->(o));
