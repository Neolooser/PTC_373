"""Export Swift organigramme content and images for a private Storage bucket."""

import argparse
import json
from pathlib import Path
import re
import shutil
import unicodedata


def strings(source, key):
    match = re.search(rf"let {key}\s*=\s*\[([^\]]*)\]", source)
    if not match:
        return []
    return [value.replace(r"\n", "\n") for value in re.findall(r'"([^"]*)"', match[1])]


def detail(source):
    text = re.findall(r'(?<!\.)\bText\("([^"]*)"\)', source)
    image = re.search(r'Image\("([^"]+)"\)', source)
    return {
        "heading": text[:2],
        "image": image[1] if image else "",
        "members": strings(source, "membres"),
        "missions": re.findall(r'\btext:\s*"([^"]+)"', source),
    }


def export(root, destination):
    swift = root / "PTC 373"
    organigramme = swift / "Views/HomeMenuView/Organigramme"
    groups_source = (organigramme / "DétailsOrganigramme.swift").read_text()
    groups = []
    for title, variable, color in [
        ("Services", "services", "red"),
        ("Référents", "referents", "orange"),
        ("Tuteurs", "tuteurs", "green"),
        ("Associatif", "associations", "purple"),
    ]:
        match = re.search(rf"let {variable}\s*=\s*\[([^\]]*)\]", groups_source)
        if not match:
            raise ValueError(f"Groupe absent dans Swift: {title}")
        entries = []
        for label, image, tint in re.findall(
            r'\("([^"]+)", "([^"]*)", Color\.(\w+)\)', match[1]
        ):
            entry = {"title": label.replace(r"\n", "\n"), "image": image, "color": tint}
            if title in {"Services", "Associatif"}:
                names = {"Prévision": "Prevision", "Formation / Sport": "FormationSport"}
                path = organigramme / ("Services" if title == "Services" else "Asso")
                entry["detail"] = detail((path / f"{names.get(label, label)}.swift").read_text())
            elif title == "Référents":
                entry["detail"] = {"heading": [f"Détails du référent {label}"]}
            entries.append(entry)
        groups.append({"title": title, "image": title, "color": color, "entries": entries})

    main = (organigramme / "Organigramme.swift").read_text()
    heading = re.findall(r'Text\("([^"]+)"\)', main)[:4]
    destination.mkdir(parents=True, exist_ok=True)
    images = destination / "images"
    images.mkdir(exist_ok=True)
    files = {}
    for folder in (swift / "Assets.xcassets").rglob("*.imageset"):
        name = unicodedata.normalize("NFC", folder.stem)
        metadata = json.loads((folder / "Contents.json").read_text())
        filename = next((item["filename"] for item in metadata["images"] if "filename" in item), None)
        if filename:
            normalized = unicodedata.normalize("NFC", filename)
            original = next(
                (path for path in folder.iterdir()
                 if unicodedata.normalize("NFC", path.name) == normalized),
                None,
            )
            if original:
                files[name] = original

    items = [group for group in groups]
    for group in groups:
        for entry in group["entries"]:
            items.append(entry)
            if "detail" in entry:
                items.append(entry["detail"])
    leader = {"image": "chef_centre", "heading": heading}
    items.append(leader)
    for item in items:
        source = files.get(unicodedata.normalize("NFC", item.get("image", "")))
        if source:
            filename = unicodedata.normalize("NFC", source.parent.stem) + source.suffix.lower()
            shutil.copyfile(source, images / filename)
            item["image"] = f"images/{filename}"
        else:
            item.pop("image", None)
    (destination / "organigramme.json").write_text(
        json.dumps({"leader": leader, "groups": groups}, ensure_ascii=False, indent=2) + "\n"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    export(Path(__file__).resolve().parents[3], args.destination)
