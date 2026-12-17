"""Identify the starting build in Studio without running any game code."""
import os
import re


def label(place, revision=None):
    if revision is None:
        return f"Build {place} local", "local"
    if not re.fullmatch("[0-9a-f]{40}", revision):
        raise ValueError("Invalid GitHub revision")
    return f"Build {place} {revision[:8]}", revision


def add_origin(tree, place):
    storage = tree.setdefault("ServerStorage", {"$className": "ServerStorage"})
    name, revision = label(place, os.environ.get("GITHUB_SHA"))
    storage[name] = {"$className": "StringValue", "$properties": {"Value": revision}}


def origin_fields(doc):
    for item in doc.findall("./Item[@class='ServerStorage']/Item[@class='StringValue']"):
        props = item.find("Properties")
        name = props.find("string[@name='Name']")
        if (name.text or "").startswith("Build "):
            yield name, props.find("string[@name='Value']")


def verify_origin(doc, place, *, downloaded=False):
    actual = [(n.text, v.text if v is not None else None) for n, v in origin_fields(doc)]
    revision = os.environ.get("GITHUB_SHA")
    if downloaded and revision is None and len(actual) == 1 and actual[0][1] != "local":
        revision = actual[0][1]
    if actual != [label(place, revision)]:
        raise ValueError(f"{place}.rbxlx has missing, mixed or incorrect build origin")
