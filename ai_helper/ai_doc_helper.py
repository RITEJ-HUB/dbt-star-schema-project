"""
AI documentation helper for dbt.

Reads target/manifest.json (and target/catalog.json if present), extracts ONLY verified
facts (tables, columns, types, tests), then writes column descriptions from those facts.

Modes:
  --mode template   no API, no internet: descriptions built directly from the facts
  --mode llm        asks Claude to write the descriptions from the facts only
                    (needs: pip install anthropic, and ANTHROPIC_API_KEY set)

A guard check rejects any description that mentions a table/column not in the manifest.

Usage (from the dbt project folder):
  python ai_doc_helper.py --mode template
  python ai_doc_helper.py --mode llm
"""
import argparse
import json
import os
import re
import sys
from pathlib import Path

NO_INFO = "No information available."


# ---------- 1. Extract verified facts ----------
def load_json(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def extract_facts(target_dir):
    manifest = load_json(Path(target_dir) / "manifest.json")
    catalog_path = Path(target_dir) / "catalog.json"
    catalog = load_json(catalog_path) if catalog_path.exists() else {"nodes": {}}

    project = manifest["metadata"].get("project_name")
    nodes = manifest["nodes"]

    facts = {}
    for uid, n in nodes.items():
        if n["resource_type"] in ("model", "seed", "snapshot") and n.get("package_name") == project:
            cols = {}
            for cname, c in n.get("columns", {}).items():
                cols[cname] = {"declared_description": c.get("description", ""), "type": None, "tests": []}
            # actual columns + types from catalog (if available)
            cat = catalog.get("nodes", {}).get(uid, {})
            for cname, c in cat.get("columns", {}).items():
                key = next((k for k in cols if k.lower() == cname.lower()), cname)
                cols.setdefault(key, {"declared_description": "", "type": None, "tests": []})
                cols[key]["type"] = c.get("type")
            facts[uid] = {
                "name": n["name"],
                "resource_type": n["resource_type"],
                "declared_description": n.get("description", ""),
                "columns": cols,
            }

    # attach tests to columns
    for n in nodes.values():
        if n["resource_type"] != "test":
            continue
        target = (n.get("attached_node") or "")
        col = n.get("column_name")
        meta = n.get("test_metadata") or {}
        if target in facts and col:
            cols = facts[target]["columns"]
            key = next((k for k in cols if k.lower() == col.lower()), col)
            cols.setdefault(key, {"declared_description": "", "type": None, "tests": []})
            kwargs = meta.get("kwargs", {})
            test = {"test": meta.get("name", n["name"])}
            if test["test"] == "relationships":
                test["to"] = re.sub(r"ref\('([^']+)'\)", r"\1", str(kwargs.get("to", "")))
                test["field"] = kwargs.get("field")
            cols[key]["tests"].append(test)
    return facts


# ---------- 2. Generate descriptions ----------
def describe_template(col_name, col):
    parts = []
    if col["type"]:
        parts.append(f"Column of type {col['type']}.")
    for t in col["tests"]:
        if t["test"] == "not_null":
            parts.append("Must never be empty (not_null test).")
        elif t["test"] == "unique":
            parts.append("Each value must appear only once (unique test).")
        elif t["test"] == "relationships":
            parts.append(f"Every value must exist in `{t['to']}`.`{t['field']}` (relationships test).")
        else:
            parts.append(f"Checked by the {t['test']} test.")
    if col["declared_description"]:
        parts.insert(0, col["declared_description"])
    return " ".join(parts) if parts else NO_INFO


def describe_llm(table_facts):
    import anthropic  # pip install anthropic

    client = anthropic.Anthropic()
    prompt = (
        "You document dbt columns. Use ONLY the facts in the JSON below. "
        "Never guess business meaning from a column name. If the facts say nothing about a column, "
        f'write exactly "{NO_INFO}". Refer to other tables/columns only if they appear in the JSON, '
        "and wrap them in backticks. Answer with a JSON object {column_name: description} and nothing else.\n\n"
        + json.dumps(table_facts, indent=2)
    )
    resp = client.messages.create(
        model=os.environ.get("CLAUDE_MODEL", "claude-sonnet-5-5"),
        max_tokens=1500,
        messages=[{"role": "user", "content": prompt}],
    )
    text = "".join(b.text for b in resp.content if b.type == "text")
    text = re.sub(r"^```(?:json)?|```$", "", text.strip(), flags=re.M).strip()
    return json.loads(text)


# ---------- 3. Guard check ----------
def guard(descriptions, table_name, facts):
    """Reject columns/identifiers that are not in the manifest."""
    known_cols = set()
    known_tables = {f["name"] for f in facts.values()}
    for f in facts.values():
        known_cols |= {c.lower() for c in f["columns"]}
    own_cols = {c.lower() for c in next(f for f in facts.values() if f["name"] == table_name)["columns"]}

    clean, rejected = {}, []
    for col, desc in descriptions.items():
        if col.lower() not in own_cols:
            rejected.append((col, "column not in manifest"))
            continue
        bad = [i for i in re.findall(r"`([^`]+)`", desc)
               if i.lower() not in known_cols and i not in known_tables]
        if bad:
            rejected.append((col, f"unknown identifiers: {bad}"))
            clean[col] = NO_INFO
        else:
            clean[col] = desc
    return clean, rejected


# ---------- 4. Write output ----------
def write_outputs(results, out_dir):
    out = Path(out_dir)
    out.mkdir(exist_ok=True)
    md = ["# Generated column documentation", "",
          "_Generated only from manifest.json facts. Review before use._", ""]
    yml = ["version: 2", "", "models:"]
    for table, cols in results.items():
        md += [f"## {table}", "", "| Column | Description |", "|---|---|"]
        yml += [f"  - name: {table}", "    columns:"]
        for c, d in cols.items():
            md.append(f"| `{c}` | {d} |")
            yml += [f"      - name: {c}", f"        description: {json.dumps(d)}"]
        md.append("")
    (out / "generated_docs.md").write_text("\n".join(md), encoding="utf-8")
    (out / "generated_descriptions.yml").write_text("\n".join(yml) + "\n", encoding="utf-8")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", default="target")
    ap.add_argument("--mode", choices=["template", "llm"], default="template")
    ap.add_argument("--out", default="ai_docs")
    args = ap.parse_args()

    if not (Path(args.target) / "manifest.json").exists():
        sys.exit("manifest.json not found. Run `dbt docs generate` first.")

    facts = extract_facts(args.target)
    results, all_rejected = {}, []
    for f in facts.values():
        if args.mode == "llm":
            raw = describe_llm({"table": f["name"], "type": f["resource_type"], "columns": f["columns"]})
        else:
            raw = {c: describe_template(c, v) for c, v in f["columns"].items()}
        clean, rejected = guard(raw, f["name"], facts)
        results[f["name"]] = clean
        all_rejected += [(f["name"], c, why) for c, why in rejected]

    write_outputs(results, args.out)
    print(f"Documented {len(results)} tables -> {args.out}/generated_docs.md and generated_descriptions.yml")
    if all_rejected:
        print("Guard rejected:")
        for t, c, why in all_rejected:
            print(f"  - {t}.{c}: {why}")


if __name__ == "__main__":
    main()
