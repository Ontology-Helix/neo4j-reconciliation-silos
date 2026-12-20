"""Épreuve sans Neo4j : régénération à l'identique et intégrité des clés étrangères."""
import csv, subprocess, sys, tempfile, unittest
from pathlib import Path
ICI = Path(__file__).parent
def lire(d, nom):
    with open(Path(d) / nom, newline="", encoding="utf-8") as f: return list(csv.DictReader(f))
class Donnees(unittest.TestCase):
    def test_regeneration_identique(self):
        with tempfile.TemporaryDirectory() as tmp:
            subprocess.run([sys.executable, str(ICI / "data/generer_csv.py"), tmp], check=True, capture_output=True, timeout=60)
            for f in sorted(Path(tmp).glob("*.csv")):
                self.assertEqual(f.read_bytes(), (ICI / "data" / f.name).read_bytes(), f.name)
            self.assertEqual(len(list(Path(tmp).glob("*.csv"))), len(list((ICI / "data").glob("*.csv"))))
    def test_cles_etrangeres(self):
        ids = lambda nom, col: {r[col] for r in lire(ICI / "data", nom)}
        ref = {"clients": ids("clients.csv", "client_id"), "niveaux": ids("niveaux.csv", "niveau_id"),
               "fournisseurs": ids("fournisseurs.csv", "fournisseur_id"), "produits": ids("produits.csv", "produit_id"),
               "canaux": ids("canaux.csv", "canal_id"), "offres": ids("offres.csv", "offre_id")}
        regles = [("clients.csv", "niveau_id", "niveaux"), ("produits.csv", "fournisseur_id", "fournisseurs"),
                  ("offre_niveaux.csv", "offre_id", "offres"), ("offre_niveaux.csv", "niveau_id", "niveaux"),
                  ("offre_canaux.csv", "offre_id", "offres"), ("offre_canaux.csv", "canal_id", "canaux"),
                  ("achats.csv", "client_id", "clients"), ("achats.csv", "produit_id", "produits"), ("achats.csv", "canal_id", "canaux"),
                  ("consultations.csv", "client_id", "clients"), ("consultations.csv", "produit_id", "produits"),
                  ("consultations.csv", "canal_id", "canaux")]
        for fichier, col, cible in regles:
            rows = lire(ICI / "data", fichier)
            self.assertTrue(rows, fichier)
            for r in rows: self.assertIn(r[col], ref[cible], f"{fichier}.{col}={r[col]}")
    def test_unicite_et_volume(self):
        for fichier, col in (("achats.csv", "achat_id"), ("consultations.csv", "consultation_id"), ("clients.csv", "client_id")):
            v = [r[col] for r in lire(ICI / "data", fichier)]
            self.assertEqual(len(v), len(set(v)), fichier)
        self.assertGreaterEqual(len(lire(ICI / "data", "achats.csv")), 24)
if __name__ == "__main__": unittest.main()
