"""Génère les 3 CSV fictifs du cas e-commerce (graine fixe : reproductible). Anomalies volontaires, listées dans ANOMALIES.md."""
import csv, random, sys, datetime as dt
from pathlib import Path
random.seed(20261219)
PRENOMS = ["Lea","Hugo","Ines","Noah","Chloe","Louis","Jade","Adam","Lina","Jules","Emma","Leo","Alice","Tom","Sarah","Nina","Paul","Rose","Sami","Iris"]
NOMS = ["Martin","Bernard","Petit","Robert","Richard","Durand","Leroy","Moreau","Simon","Laurent","Michel","Garcia","David","Bertrand","Roux"]
SEG = ["Standard","Premium","VIP"]
def clients():
    rows=[]
    for i in range(1,41):
        p,n=random.choice(PRENOMS),random.choice(NOMS)
        rows.append(dict(client_id=f"CRM-{i:04d}",email=f"{p.lower()}.{n.lower()}{i}@exemple.test",nom=f"{p} {n}",segment=random.choice(SEG),date_creation=str(dt.date(2025,1,1)+dt.timedelta(days=random.randint(0,300)))))
    # Doublons volontaires : même personne, email en casse/espaces différents, autre identifiant CRM
    for k,src in enumerate([3,7,12,19,28]):
        d=dict(rows[src-1]); d["client_id"]=f"CRM-{900+k:04d}"
        d["email"]=(" "+d["email"].upper()+" ") if k%2==0 else d["email"].replace("@","@ ").replace(" ","")[:-5].upper()+".TEST"
        d["nom"]=d["nom"].upper(); rows.append(d)
    return rows
def ventes(cl):
    rows=[]; emails=[c["email"] for c in cl[:40]]
    for i in range(1,121):
        rows.append(dict(commande_id=f"ERP-{i:05d}",email_client=random.choice(emails),date_commande=str(dt.date(2025,6,1)+dt.timedelta(days=random.randint(0,180))),montant_eur=f"{random.uniform(15,480):.2f}",canal=random.choice(["web","mobile","marketplace"])))
    rows.append(dict(commande_id="ERP-00121",email_client="inconnu.absent@exemple.test",date_commande="2025-09-14",montant_eur="89.90",canal="web"))   # client absent du CRM
    rows.append(dict(commande_id="ERP-00122",email_client=emails[4],date_commande="2025-10-02",montant_eur="-45.00",canal="web"))                       # montant négatif
    rows.append(dict(rows[9]))                                                                                                                              # ligne dupliquée à l'identique
    return rows
def tickets(vt):
    rows=[]; vs=vt[:120]
    for i in range(1,51):
        v=random.choice(vs); d=dt.date.fromisoformat(v["date_commande"])+dt.timedelta(days=random.randint(1,40))
        rows.append(dict(ticket_id=f"SAV-{i:04d}",commande_id=v["commande_id"],email_client=v["email_client"],date_ticket=str(d),motif=random.choice(["retard","colis_endommage","produit_non_conforme","remboursement","question"]),statut=random.choice(["ouvert","resolu","escalade"])))
    v=vs[20]; rows.append(dict(ticket_id="SAV-0051",commande_id=v["commande_id"],email_client=v["email_client"],date_ticket=str(dt.date.fromisoformat(v["date_commande"])-dt.timedelta(days=5)),motif="retard",statut="ouvert"))  # ticket AVANT la commande
    rows.append(dict(ticket_id="SAV-0052",commande_id="ERP-99999",email_client=vs[0]["email_client"],date_ticket="2025-11-03",motif="remboursement",statut="escalade"))  # commande inexistante
    rows.append(dict(rows[4]))                                                                                                     # identifiant de ticket dupliqué
    rows.append(dict(ticket_id="SAV-0054",commande_id=vs[33]["commande_id"],email_client=vs[33]["email_client"],date_ticket="2025-12-01",motif="",statut="ouvert"))  # motif vide
    return rows
def ecrire(dossier):
    dossier=Path(dossier); dossier.mkdir(parents=True,exist_ok=True)
    random.seed(20261219); c=clients(); v=ventes(c); t=tickets(v)
    for nom,rows in (("clients_crm.csv",c),("ventes_erp.csv",v),("tickets_sav.csv",t)):
        with open(dossier/nom,"w",newline="",encoding="utf-8") as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
        print(dossier/nom,len(rows),"lignes")
if __name__=="__main__":
    for d in sys.argv[1:]: ecrire(d)
