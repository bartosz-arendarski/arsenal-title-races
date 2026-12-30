"""Check the Power BI project against the built tables and Microsoft's report schemas.

Run read_power_bi_model.ps1 first, then: python scripts/check_power_bi_project.py <its output file>
It does not run the measures. Only Power BI's own engine can do that.
"""
import json
import re
import sys
from pathlib import Path
from urllib.request import urlopen

import duckdb
import jsonschema
import referencing
from referencing.jsonschema import DRAFT7

ROOT = Path(__file__).resolve().parent.parent
PROJECT = ROOT / "power_bi"
MODEL = PROJECT / "title_races.SemanticModel/definition"
TYPES = {"VARCHAR": "string", "INTEGER": "int64", "DATE": "dateTime", "BOOLEAN": "boolean"}
SCHEMAS = "https://developer.microsoft.com/json-schemas/"


def as_text(value):
    return "\n".join(value) if isinstance(value, list) else value


def squash(text):
    return "".join(text.split())


def check_columns(tables, db):
    """Every column must have the same name and type in Power BI as in DuckDB."""
    built = {row[0] for row in db.execute("show tables").fetchall() if row[0].startswith(("dim_", "fct_"))}
    if built != set(tables):
        yield f"tables differ: {sorted(built ^ set(tables))}"
    # Microsoft's library ignores a listed table that has no file, so compare the list here.
    listed = re.findall(r"^ref table (\w+)", (MODEL / "model.tmdl").read_text(), re.M)
    if set(listed) != set(tables):
        yield f"model.tmdl lists other tables: {sorted(set(listed) ^ set(tables))}"
    for name in built & set(tables):
        expected = {row[0]: TYPES[row[1]] for row in db.execute(f"describe {name}").fetchall()}
        found = {column["sourceColumn"]: column["dataType"] for column in tables[name]["columns"]}
        if expected != found:
            yield f"{name}: columns differ: {sorted(set(expected.items()) ^ set(found.items()))}"
        if any(column["name"] != column["sourceColumn"] for column in tables[name]["columns"]):
            yield f"{name}: a column is renamed"
        if f"{name}.parquet" not in as_text(tables[name]["partitions"][0]["source"]["expression"]):
            yield f"{name}: reads another table's file"


def check_relationships(relationships, tables, db):
    """Each one must run from many rows to one, with no value missing on the one side."""
    types = {(name, column["name"]): column["dataType"] for name in tables for column in tables[name]["columns"]}
    for link in relationships:
        many, key = f"{link['fromTable']}.{link['fromColumn']}", f"{link['toTable']}.{link['toColumn']}"
        if types[link["fromTable"], link["fromColumn"]] != types[link["toTable"], link["toColumn"]]:
            yield f"{many} to {key}: the types differ"
            continue
        repeats, missing = db.execute(
            f"select (select count(*) - count(distinct {link['toColumn']}) from {link['toTable']}), "
            f"(select count(*) from {link['fromTable']} where {link['fromColumn']} not in "
            f"(select {link['toColumn']} from {link['toTable']}))"
        ).fetchone()
        if repeats or missing:
            yield f"{many} to {key}: {repeats} repeated keys, {missing} rows without a match"


def check_measures(measures, fields):
    """Each measure must use real columns and match the one in docs/power_bi.md."""
    guide = (ROOT / "docs/power_bi.md").read_text()
    code = "\n\n".join(re.findall(r"```dax\n(.*?)```", guide, re.S))
    documented = dict(
        re.match(r"(.+?) =\s*(.*)", block.strip(), re.S).groups() for block in code.split("\n\n") if block.strip()
    )
    if set(documented) != set(measures):
        yield f"measures differ from the guide: {sorted(set(documented) ^ set(measures))}"
    for name, expression in measures.items():
        for table, column in re.findall(r"(\w+)\[(\w+)\]", expression):
            if (table, column) not in fields:
                yield f"{name}: there is no {table}[{column}]"
        if name in documented and squash(documented[name]) != squash(expression):
            yield f"{name}: the guide has a different formula"


def find_fields(node, names=None):
    """Yield every table and field that a report file uses."""
    if isinstance(node, list):
        for item in node:
            yield from find_fields(item, names)
    elif isinstance(node, dict):
        names = {**(names or {}), **{source["Name"]: source["Entity"] for source in node.get("From", [])}}
        for kind in ("Column", "Measure"):
            if kind in node:
                source = node[kind]["Expression"]["SourceRef"]
                yield source.get("Entity") or names[source["Source"]], node[kind]["Property"]
        for item in node.values():
            yield from find_fields(item, names)


def check_report(fields):
    """Each file must follow Microsoft's schema and use fields that exist in the model."""

    def fetch(url):
        with urlopen(url, timeout=30) as answer:
            return json.load(answer)

    registry = referencing.Registry(retrieve=lambda url: DRAFT7.create_resource(fetch(url)))
    files = [file for file in PROJECT.rglob("*") if file.suffix in {".json", ".pbip", ".pbir", ".pbism"}]
    for file in files:
        if ".pbi" in file.parts:
            continue
        content = json.loads(file.read_text())
        url = content["$schema"]
        if not url.startswith(SCHEMAS):
            yield f"{file.name}: unexpected schema {url}"
            continue
        validator = jsonschema.Draft7Validator({**fetch(url), "$id": url}, registry=registry)
        for error in validator.iter_errors(content):
            yield f"{file.relative_to(PROJECT)}: {error.message[:200]}"
        for field in find_fields(content):
            if field not in fields:
                yield f"{file.relative_to(PROJECT)}: there is no {field[0]}[{field[1]}]"


def main(model_file):
    model = json.loads(Path(model_file).read_text())["model"]
    tables = {table["name"]: table for table in model["tables"]}
    measures = {m["name"]: as_text(m["expression"]) for table in tables.values() for m in table.get("measures", [])}
    fields = {(name, item["name"]) for name, table in tables.items() for item in table["columns"]}
    report_fields = fields | {(name, m["name"]) for name, table in tables.items() for m in table.get("measures", [])}
    with duckdb.connect(str(ROOT / "arsenal.duckdb"), read_only=True) as db:
        problems = [
            *check_columns(tables, db),
            *check_relationships(model["relationships"], tables, db),
            *check_measures(measures, fields),
            *check_report(report_fields),
        ]
    print("\n".join(problems) or f"{len(tables)} tables, {len(measures)} measures and the report agree")
    return bool(problems)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1]))
