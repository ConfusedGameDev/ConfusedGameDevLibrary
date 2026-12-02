#!/usr/bin/env python3
"""Regenerate the study table and cost summary in README.md, and the tracked ParityReport.md.

    python make_readme_table.py

Reads the node wrappers, GlslStudiesCosts.json and the last full parity report (parity/out/report.md).
"""
import glob, json, os, re, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
G = os.path.normpath(os.path.join(HERE, "..", "..")).replace(os.sep, "/")
PKG = os.path.normpath(os.path.join(G, "..", "..")).replace(os.sep, "/")
R = G + "/README.md"
TIER_B = ("textiles", "plants", "print", "animal", "wear", "mechanical", "ice")
ORDER = ["sculpt", "materials"] + list(TIER_B)

costs = {s["key"]: s for s in json.load(open(PKG + "/02.Graphics/GlslStudies/GlslStudiesCosts.json"))["studies"]}
cj = json.load(open(PKG + "/02.Graphics/GlslStudies/GlslStudiesCosts.json"))
par = {}
for ln in open(G + "/Tools~/parity/out/report.md", encoding="utf-8"):
    c = [x.strip() for x in ln.split("|")]
    if len(c) > 8 and c[-2] in ("pass", "FAIL", "known"):
        par[c[1]] = (c[3], c[-2])
shutil.copyfile(G + "/Tools~/parity/out/report.md", G + "/Tools~/parity/ParityReport.md")

specs = {}
for p in glob.glob(G + "/Tools~/graphs/samples/*/*.json"):
    coll, stem = os.path.basename(os.path.dirname(p)), os.path.basename(p)[:-5]
    specs[(coll, stem)] = json.load(open(p))["graph"]
specs[("sculpt", "01_terrace")] = "sculpt/Terrace Sample"
specs[("materials", "15_leather")] = "materials/Leather Sample"
specs[("textiles", "01_stockinette_knit_loops")] = "textiles/Stockinette Knit Sample"
pname = {("sculpt", "01_terrace"): "terrace_height", ("materials", "15_leather"): "leather_height",
         ("textiles", "01_stockinette_knit_loops"): "stockinette_study"}

rows, counts = [], {}
for f in sorted(glob.glob(PKG + "/02.Graphics/GlslStudies/Shaders/Nodes/*/*.Node.hlsl"),
                key=lambda f: (ORDER.index(os.path.basename(os.path.dirname(f))), f)):
    s = open(f, encoding="utf-8").read()
    coll, stem = os.path.basename(os.path.dirname(f)), os.path.basename(f)[:-10]
    key = re.search(r"<sg:ProviderKey>(.*?)</sg:ProviderKey>", s).group(1)
    name = re.search(r"<sg:DisplayName>(.*?)</sg:DisplayName>", s).group(1)
    c = costs.get(key)
    cost = "not rated" if c is None else f"{c['rating']}, {'about ' if c['extrapolated'] else ''}{c['ms']:.1f} ms"
    if c:
        counts[c["rating"]] = counts.get(c["rating"], 0) + 1
    db, res = par.get(pname.get((coll, stem), f"{coll}_{stem}"), ("-", "missing"))
    tier = "B" if coll in TIER_B else "A"
    rows.append(f"| `{coll}/{stem}` | {tier} | {coll.capitalize()} / {name} | `{key}` | {db} | {cost} | `Graphs/{specs[(coll, stem)]}` |")

table = "\n".join(["| Study | Tier | Node (search \"GLSL Studies\") | Provider key | Parity (dB) | Cost at 1080p | Sample |",
                   "| --- | --- | --- | --- | --: | --- | --- |"] + rows)
t = open(R, encoding="utf-8").read()
a, b = t.index("<!-- studies:begin -->"), t.index("<!-- studies:end -->")
t = t[:a] + "<!-- studies:begin -->\n" + table + "\n" + t[b:]
summary = ", ".join(f"{counts.get(k, 0)} {k}" for k in ("Cheap", "Medium", "Heavy"))
t = re.sub(r"<!-- costsummary -->.*?<!-- /costsummary -->",
           f"<!-- costsummary -->{summary} on {cj['gpu']} ({cj['api']})<!-- /costsummary -->", t, flags=re.S)
open(R, "w", encoding="utf-8", newline="\n").write(t)
print(len(rows), "rows;", summary, "; parity fails:", [k for k, v in par.items() if v[1] == "FAIL"],
      "; known exceptions:", len([k for k, v in par.items() if v[1] == "known"]))
