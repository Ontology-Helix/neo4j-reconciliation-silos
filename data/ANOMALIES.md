# Anomalies volontaires (données fictives, graine 20261219, `generer_csv.py`)

| Fichier | Anomalie | Lignes | Contrôle |
|---|---|---|---|
| clients_crm.csv | 5 doublons : même personne, email en majuscules et/ou entouré d'espaces, autre identifiant | CRM-0900 à CRM-0904 | 03_controles n° 1 |
| ventes_erp.csv | Commande d'un client absent du CRM | ERP-00121 | n° 2 |
| ventes_erp.csv | Montant négatif | ERP-00122 | n° 3 |
| ventes_erp.csv | Ligne dupliquée à l'identique | dernière ligne (= ERP-00010) | absorbée par MERGE |
| tickets_sav.csv | Ticket daté avant sa commande | SAV-0051 | n° 4 |
| tickets_sav.csv | Ticket sur une commande inexistante | SAV-0052 (ERP-99999) | n° 5 |
| tickets_sav.csv | Identifiant de ticket dupliqué | dernière ligne (= SAV-0005) | absorbée par MERGE |
| tickets_sav.csv | Motif vide | SAV-0054 | n° 6 |
