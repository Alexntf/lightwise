"""Vérifie les catalogues de textes : rien d'oublié, rien de périmé.

usage : langues.py DOSSIER_STRINGSDATA CATALOGUE...
Le premier catalogue doit contenir exactement les textes trouvés par le compilateur.
"""
import glob
import json
import re
import sys

LANGUES = ["en", "de", "es", "it", "ja"]
# Un texte qui cite un bouton ou un mode doit reprendre sa traduction.
CITATIONS = [("Touchez cette zone, puis « Figer »", "Figer"),
             ("À régler une fois. Positif = photos plus sombres, à l'inverse du bouton « Corr. ».", "Corr."),
             ("Trop sombre : pose B, en mode Ouverture", "Ouverture")]
erreurs = []


def places(texte):
    """Les emplacements « %@ », numérotés : [(1, '@'), (2, '@')]."""
    trouves = re.findall(r"%(?:(\d+)\$)?(@|l*[dufg]|%)", texte)
    if texte.count("%") != sum(2 if t == "%" else 1 for _, t in trouves):
        return None
    return sorted((int(n) if n else i, t) for i, (n, t) in enumerate(trouves, 1))


catalogues = [json.load(open(f)) for f in sys.argv[2:]]
for fichier, catalogue in zip(sys.argv[2:], catalogues):
    if catalogue["sourceLanguage"] != "fr":
        erreurs.append(f"{fichier} : la langue source doit être fr")
    for cle, fiche in catalogue["strings"].items():
        textes = fiche.get("localizations", {})
        inconnues = set(textes) - set(LANGUES) - {"fr"}
        if inconnues:
            erreurs.append(f"{cle!r} : langue inattendue {inconnues}")
        for langue in LANGUES + (["fr"] if "fr" in textes else []):
            unite = textes.get(langue, {}).get("stringUnit", {})
            if unite.get("state") != "translated" or not unite.get("value", "").strip():
                erreurs.append(f"{cle!r} : {langue} manque ou reste à relire")
            elif places(unite["value"]) is None or places(unite["value"]) != places(cle):
                erreurs.append(f"{cle!r} : {langue} n'a pas les mêmes emplacements")

textes = catalogues[0]["strings"]
code = set()
for fichier in glob.glob(sys.argv[1] + "/*.stringsdata"):
    for table in json.load(open(fichier))["tables"].values():
        code |= {entree["key"] for entree in table}
erreurs += [f"{cle!r} : dans le code, pas dans le catalogue" for cle in sorted(code - set(textes))]
erreurs += [f"{cle!r} : dans le catalogue, plus dans le code" for cle in sorted(set(textes) - code)]
for phrase, bouton in CITATIONS:
    for langue in LANGUES:
        lire = lambda cle: textes[cle]["localizations"][langue]["stringUnit"]["value"]
        if phrase in textes and lire(bouton) not in lire(phrase):
            erreurs.append(f"{phrase!r} : {langue} ne cite pas {lire(bouton)!r}")

if erreurs:
    sys.exit("\n".join(erreurs))
print(f"Langues : {sum(len(c['strings']) for c in catalogues)} textes × {len(LANGUES)} langues, {len(code)} dans le code")
