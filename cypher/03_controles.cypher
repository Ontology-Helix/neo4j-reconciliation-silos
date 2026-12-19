// Contrôles de qualité : chaque requête doit retrouver une anomalie volontaire de data/ANOMALIES.md.
// 1. Doublons CRM fusionnés (un client, plusieurs identifiants CRM)
MATCH (c:Client) WHERE size(c.ids_crm) > 1 RETURN c.email_norm, c.ids_crm;
// 2. Commandes d'un client absent du CRM
MATCH (c:Client {orphelin_crm:true})-[:A_PASSE]->(o) RETURN c.email_norm, o.commande_id;
// 3. Montants négatifs
MATCH (o:Commande) WHERE o.montant_eur < 0 RETURN o.commande_id, o.montant_eur;
// 4. Ticket antérieur à sa commande
MATCH (t:Ticket)-[:CONCERNE]->(o:Commande) WHERE t.date < o.date RETURN t.ticket_id, t.date, o.date;
// 5. Ticket sur une commande inexistante
MATCH (t:Ticket) WHERE NOT (t)-[:CONCERNE]->() RETURN t.ticket_id, t.commande_ref;
// 6. Ticket sans motif
MATCH (t:Ticket) WHERE t.motif IS NULL RETURN t.ticket_id;
// Plans d'exécution : comparer avec et sans contrainte
PROFILE MATCH (c:Client {email_norm:'sami.durand1@exemple.test'}) RETURN c;
