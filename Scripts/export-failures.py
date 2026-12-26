"""Exports AID Doctor's failure rules and wording for BuildKit. Run it again when they change; never edit its output.

Usage: python Scripts/export-failures.py <nocturne-cloud checkout>
"""
import json, pathlib, re, sys

billing = pathlib.Path(sys.argv[1]) / "services/billing/Services"
source = (billing / "AidDoctor/BuildFailureClassifier.cs").read_text(encoding="utf-8")
table = source[source.index("Rule[] Rules ="):source.index("HashSet<BuildFailureCause> Repairable")]
rule = re.compile(r'R\(BuildFailureCause\.(\w+),\s*@"((?:[^"]|"")*)"')
rules = [{"cause": c, "pattern": p.replace('""', '"')} for c, p in rule.findall(table)]
expected = len(re.findall(r"^\s+R\(BuildFailureCause\.", table, re.M))
if not rules or len(rules) != expected:
    sys.exit(f"Read {len(rules)} of {expected} rules: the table's form has changed.")
copy = json.loads((billing / "OsaidBuilds/failure-copy.json").read_text(encoding="utf-8"))
for app, causes in copy.items():
    if missing := {r["cause"] for r in rules} - causes.keys():
        sys.exit(f"{app} has no wording for {missing}")
out = pathlib.Path(__file__).parent.parent / "Sources/BuildKitCore/Resources"
for name, value in (("failure-rules.json", rules), ("failure-copy.json", copy)):
    (out / name).write_text(json.dumps(value, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
print(f"{len(rules)} rules, {len(copy)} apps")
