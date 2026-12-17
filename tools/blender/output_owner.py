"""Protect the paired scene files from another Blender generator."""
from pathlib import Path
import re


def check_owner(name, source):
    catalog = Path(__file__).resolve().parents[1] / "manifest.gd"
    text = catalog.read_text(encoding="utf-8")
    # Windows treats even two differently capitalized names as one file.
    pairs = re.findall(r'^\s*"(\w+)"\s*:\s*\[\s*"(\w+)"', text, re.M)
    owners = [maker for key, maker in pairs if key.casefold() == name.casefold()]
    if owners and owners != [Path(source).stem]:
        raise ValueError(f"{name} belongs to {owners}, refused output by {source}")
