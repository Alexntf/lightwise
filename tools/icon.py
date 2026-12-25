"""Dessine l'icône de Lightwise : 6 ouvertures à plat qui se ferment vers la lumière."""
from pathlib import Path
from main_levee import soleil
soleil().save(Path(__file__).parent.parent / "Sources/Assets.xcassets/AppIcon.appiconset/icon.png")
