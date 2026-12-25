"""Dessine l'icône de Lightwise : 7 ouvertures qui se ferment vers la lumière."""
from pathlib import Path
from lignes import aube7
aube7().save(Path(__file__).parent.parent / "Sources/Assets.xcassets/AppIcon.appiconset/icon.png")
