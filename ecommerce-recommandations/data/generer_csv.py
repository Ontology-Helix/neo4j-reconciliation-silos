"""Génère les CSV du module « E-commerce : recommandations de produits » (graine fixe : reproductible)."""
import csv, random, sys, datetime as dt
from pathlib import Path
GRAINE = 20261220
CLIENTS = [  # statut commercial et niveau de fidélité : deux attributs distincts
    ("CLI-001", "Marie Dupont", "VIP", "NIV-4"),
    ("CLI-002", "Lucas Bernard", "Standard", "NIV-2"),
    ("CLI-003", "Sophie Martin", "Premium", "NIV-3"),
    ("CLI-004", "David Moreau", "Standard", "NIV-1"),
]
NIVEAUX = [("NIV-1", "Bronze", 1), ("NIV-2", "Silver", 2), ("NIV-3", "Gold", 3), ("NIV-4", "Platinum", 4)]
FOURNISSEURS = [("FOU-1", "AlpineTech", "France"), ("FOU-2", "GlobalParts", "Allemagne"), ("FOU-3", "RapidSupply", "Espagne")]
PRODUITS = [("PRO-1", "Chaussure Running Pro", 145, "Sport & Running", "FOU-1"),
            ("PRO-2", "Montre GPS Sport", 290, "Électronique Connectée", "FOU-2"),
            ("PRO-3", "Sac Trail Ultra", 85, "Équipement Outdoor", "FOU-1"),
            ("PRO-4", "Casque Audio Pro", 199, "Audio", "FOU-3")]
CANAUX = [("CAN-1", "Application Mobile"), ("CAN-2", "Site Web E-commerce"), ("CAN-3", "Boutique Paris")]
OFFRES = [("OFF-1", "Fidélité Hiver -15%", 15), ("OFF-2", "Livraison Express Offerte", 0)]
# Règles d'applicabilité : niveau minimum et canaux admis
OFFRE_NIVEAUX = [("OFF-1", "NIV-2"), ("OFF-1", "NIV-3"), ("OFF-1", "NIV-4"), ("OFF-2", "NIV-3"), ("OFF-2", "NIV-4")]
OFFRE_CANAUX = [("OFF-1", "CAN-1"), ("OFF-1", "CAN-2"), ("OFF-2", "CAN-1"), ("OFF-2", "CAN-2"), ("OFF-2", "CAN-3")]
# Catalogue habituel de chaque client (assure des recommandations non vides)
HABITUDES = {"CLI-001": ["PRO-1", "PRO-2", "PRO-3"], "CLI-002": ["PRO-1", "PRO-3"],
             "CLI-003": ["PRO-1", "PRO-2", "PRO-4"], "CLI-004": ["PRO-2", "PRO-4"]}
def jeux():
    rnd = random.Random(GRAINE)
    achats, consultations = [], []
    base = dt.date(2026, 1, 5)
    for n in range(1, 25):
        cli = rnd.choice(CLIENTS)
        prods = rnd.sample(HABITUDES[cli[0]], rnd.randint(1, min(3, len(HABITUDES[cli[0]]))))
        canal = rnd.choice(CANAUX)[0]
        date = base + dt.timedelta(days=rnd.randint(0, 330))
        for k, p in enumerate(prods, 1):
            achats.append(dict(achat_id=f"ACH-{n:03d}-{k}", commande_id=f"CMD-{n:03d}", client_id=cli[0], produit_id=p,
                               canal_id=canal, date_achat=str(date), quantite=rnd.randint(1, 2)))
    for n in range(1, 41):
        cli = rnd.choice(CLIENTS)
        consultations.append(dict(consultation_id=f"CSL-{n:03d}", client_id=cli[0], produit_id=rnd.choice(PRODUITS)[0],
                                  canal_id=rnd.choice(CANAUX)[0], date_consultation=str(base + dt.timedelta(days=rnd.randint(0, 330)))))
    return achats, consultations
def tables():
    achats, consultations = jeux()
    t = lambda cols, rows: [dict(zip(cols, r)) for r in rows]
    return {
        "clients.csv": t(["client_id", "nom", "statut", "niveau_id"], CLIENTS),
        "niveaux.csv": t(["niveau_id", "libelle", "rang"], NIVEAUX),
        "fournisseurs.csv": t(["fournisseur_id", "nom", "pays"], FOURNISSEURS),
        "produits.csv": t(["produit_id", "nom", "prix_eur", "categorie", "fournisseur_id"], PRODUITS),
        "canaux.csv": t(["canal_id", "libelle"], CANAUX),
        "offres.csv": t(["offre_id", "libelle", "remise_pct"], OFFRES),
        "offre_niveaux.csv": t(["offre_id", "niveau_id"], OFFRE_NIVEAUX),
        "offre_canaux.csv": t(["offre_id", "canal_id"], OFFRE_CANAUX),
        "achats.csv": achats,
        "consultations.csv": consultations,
    }
def ecrire(dossier):
    dossier = Path(dossier); dossier.mkdir(parents=True, exist_ok=True)
    for nom, rows in tables().items():
        with open(dossier / nom, "w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n"); w.writeheader(); w.writerows(rows)
        print(dossier / nom, len(rows), "lignes")
if __name__ == "__main__":
    for d in sys.argv[1:]: ecrire(d)
