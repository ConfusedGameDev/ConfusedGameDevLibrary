#!/usr/bin/env python3
"""Generate the sample URP Lit Shader Graphs for the GLSL Studies nodes (FR-15).

Each graph starts from Shader Graph's own "Lit Basic" template (URP target only), drops the template's
texture nodes and wires a reflected study node (and optionally a sample "look" node) to the fragment
blocks. Run after Unity has imported the node .hlsl files (their .meta GUIDs are referenced).

    python make_sample_graphs.py --template "<Library/PackageCache/com.unity.shadergraph@*/GraphTemplates/Cross Pipeline/0_Lit Basic.shadergraph>"

Deterministic: object ids are derived from the graph name, so re-running produces identical files.
"""

import argparse
import glob
import hashlib
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PACKAGE_ROOT = os.path.normpath(os.path.join(HERE, "..", "..", "..", ".."))
GRAPHICS = os.path.join(PACKAGE_ROOT, "02.Graphics", "GlslStudies")
NODES = os.path.join(GRAPHICS, "Shaders", "Nodes")
GRAPHS = os.path.join(GRAPHICS, "Graphs")
LOOKS = os.path.join(GRAPHS, "GlslStudiesSampleLooks.hlsl")

# graph file -> study node (+ optional look node) and wiring.
# wires: (from_node, from_param, to_node_or_block, to_param); blocks are 'block:BaseColor' etc.
SAMPLES = [
    {
        "graph": "sculpt/Terrace Sample.shadergraph",
        "nodes": {"study": (os.path.join(NODES, "sculpt", "01_terrace.Node.hlsl"), "GlslStudies_Sculpt_Terrace"),
                  "look": (LOOKS, "GlslStudies_Sample_TerraceLook")},
        "wires": [("study", "normalTS", "block:NormalTS", None),
                  *[("study", p, "look", p) for p in ("height", "waterHeight", "levelId", "tread", "riser")],
                  ("study", "bundMask", "look", "bundMask"), ("study", "foot", "look", "foot"),
                  ("study", "rowsMask", "look", "rowsMask"), ("study", "gullyMask", "look", "gullyMask"),
                  ("look", "baseColor", "block:BaseColor", None), ("look", "smoothness", "block:Smoothness", None),
                  ("look", "occlusion", "block:Occlusion", None)],
        "block_values": {},
        "values": {"study": {"scale": 2.0}},
    },
    {
        "graph": "materials/Leather Sample.shadergraph",
        "nodes": {"study": (os.path.join(NODES, "materials", "15_leather.Node.hlsl"), "GlslStudies_Materials_Leather"),
                  "look": (LOOKS, "GlslStudies_Sample_LeatherLook")},
        "wires": [("study", "normalTS", "block:NormalTS", None),
                  *[("study", p, "look", p) for p in ("follicleMask", "grainMask", "valleyMask", "wrinkleMask",
                                                      "cellId")],
                  ("study", "lodRoughness", "look", "lodRoughness"),
                  ("look", "baseColor", "block:BaseColor", None), ("look", "smoothness", "block:Smoothness", None),
                  ("look", "occlusion", "block:Occlusion", None)],
        "block_values": {},
    },
    {
        "graph": "textiles/Stockinette Knit Sample.shadergraph",
        "nodes": {"study": (os.path.join(NODES, "textiles", "01_stockinette_knit_loops.Node.hlsl"),
                            "GlslStudies_Textiles_StockinetteKnit")},
        "wires": [("study", "albedo", "block:BaseColor", None), ("study", "normalTS", "block:NormalTS", None)],
        "block_values": {"Smoothness": 0.12},
    },
]


SPECS = os.path.join(HERE, "samples")


def load_specs():
    """Per-study sample specs: samples/<collection>/<stem>.json. Keys:
         graph         "sculpt/Hammered Sample" (folder and name under Graphs/, no extension)
         function      exported wrapper function in Nodes/<collection>/<stem>.Node.hlsl
         wires         {study output parameter: fragment block}, e.g. {"normalTS": "NormalTS"}
         blocks        constant block inputs, e.g. {"BaseColor": [0.5, 0.4, 0.3], "Smoothness": 0.4}
         values        sample-specific node inputs, e.g. {"scale": 2.0} (node defaults stay upstream's)"""
    out = []
    for path in sorted(glob.glob(os.path.join(SPECS, "*", "*.json"))):
        with open(path, encoding="utf-8") as f:
            spec = json.load(f)
        coll, stem = os.path.basename(os.path.dirname(path)), os.path.splitext(os.path.basename(path))[0]
        out.append({
            "graph": spec["graph"] + ".shadergraph",
            "nodes": {"study": (os.path.join(NODES, coll, stem + ".Node.hlsl"), spec["function"])},
            "wires": [("study", p, "block:" + b, None) for p, b in spec.get("wires", {}).items()],
            "block_values": spec.get("blocks", {}),
            "values": {"study": spec.get("values", {})},
        })
    return out


def oid(*parts):
    return hashlib.md5("/".join(parts).encode()).hexdigest()


def meta_guid(path):
    with open(path + ".meta", encoding="utf-8") as f:
        m = re.search(r"^guid:\s*([0-9a-f]{32})", f.read(), re.M)
    if not m:
        raise SystemExit(f"no guid in {path}.meta (open the project in Unity first)")
    return m.group(1)


def parse_function(path, func):
    """Return (provider key, display name, [(qual, type, name, hints)]) for an exported function."""
    src = open(path, encoding="utf-8").read()
    m = re.search(r"((?:^\s*///.*\n)+)\s*UNITY_EXPORT_REFLECTION\s+void\s+" + func + r"\s*\(([^)]*)\)", src, re.M)
    if not m:
        raise SystemExit(f"{func} not found in {path}")
    doc, params = m.group(1), m.group(2)
    key = re.search(r"<sg:ProviderKey>(.*?)</sg:ProviderKey>", doc).group(1).strip()
    name = re.search(r"<sg:DisplayName>(.*?)</sg:DisplayName>", doc).group(1).strip()
    hints = {}
    for hm in re.finditer(r'<paramhints\s+name\s*=\s*"(\w+)"\s*>(.*?)</paramhints>', doc.replace("///", ""), re.S):
        hints[hm.group(1)] = hm.group(2)
    out = []
    for p in [x.strip() for x in params.replace("\n", " ").split(",") if x.strip()]:
        toks = p.split()
        qual = toks[0] if toks[0] in ("out", "inout", "in") else "in"
        ty, pname = toks[-2], toks[-1]
        out.append((qual, ty, pname, hints.get(pname, "")))
    return key, name, out


def default_of(hint, n):
    m = re.search(r"<(?:sg:)?Default>(.*?)</(?:sg:)?Default>", hint)
    if not m:
        return [0.0] * n
    try:
        vals = [float(v) for v in m.group(1).split(",")]
    except ValueError:
        return [0.0] * n
    return (vals + [0.0] * n)[:n]


def make_slot(node_id, slot_id, qual_dir, ty, pname, hint):
    slot_type = 0 if qual_dir == "in" else 1
    base = {"m_SGVersion": 0, "m_ObjectId": oid(node_id, pname, str(slot_type)), "m_Id": slot_id,
            "m_DisplayName": pname, "m_SlotType": slot_type, "m_Hidden": False, "m_HideConnector": False,
            "m_ShaderOutputName": pname, "m_StageCapability": 3, "m_CustomBinding": ""}
    if ty == "bool":
        base.update({"m_Type": "UnityEditor.ShaderGraph.BooleanMaterialSlot", "m_Value": False, "m_DefaultValue": False})
        base["m_HideConnector"] = "Static" in hint
        return base
    n = {"float": 1, "float2": 2, "float3": 3, "float4": 4}[ty]
    d = default_of(hint, n)
    if n == 1:
        base.update({"m_Type": "UnityEditor.ShaderGraph.Vector1MaterialSlot", "m_Value": d[0], "m_DefaultValue": d[0],
                     "m_Labels": [], "m_LiteralMode": False})
        return base
    vec = dict(zip("xyzw", d))
    if n == 2 and "<UV" in hint and slot_type == 0:
        base.update({"m_Type": "UnityEditor.ShaderGraph.UVMaterialSlot", "m_Value": vec, "m_DefaultValue": vec,
                     "m_Labels": [], "m_Channel": 0})
        return base
    base.update({"m_Type": f"UnityEditor.ShaderGraph.Vector{n}MaterialSlot", "m_Value": vec, "m_DefaultValue": vec,
                 "m_Labels": []})
    return base


def provider_node(graph_name, role, hlsl, func, x, y, values=None):
    node_id = oid(graph_name, role)
    key, display, params = parse_function(hlsl, func)
    slots, slot_ids, next_id = [], {}, 0
    for qual, ty, pname, hint in params:  # ProviderNode assigns ids 1..N in parameter order (inout takes two)
        for d in (["in"] if qual == "in" else ["out"] if qual == "out" else ["in", "out"]):
            next_id += 1
            slot = make_slot(node_id, next_id, d, ty, pname, hint)
            if d == "in" and values and pname in values:
                slot["m_Value"] = values[pname]   # sample-specific setting; the node default stays upstream's
            slots.append(slot)
            slot_ids[(pname, d)] = next_id
    node = {
        "m_SGVersion": 0, "m_Type": "UnityEditor.ShaderGraph.ProviderSystem.ProviderNode", "m_ObjectId": node_id,
        "m_Group": {"m_Id": ""}, "m_Name": display,
        "m_DrawState": {"m_Expanded": True, "m_Position": {"serializedVersion": "2", "x": x, "y": y,
                                                            "width": 260.0, "height": 400.0}},
        "m_Slots": [{"m_Id": s["m_ObjectId"]} for s in slots], "synonyms": [], "m_Precision": 0,
        "m_PreviewExpanded": role == "study", "m_DismissedVersion": 0, "m_PreviewMode": 0,
        "m_CustomColors": {"m_SerializableColors": []}, "m_provider": {"rid": 1000},
        "references": {"version": 2, "RefIds": [{
            "rid": 1000,
            "type": {"class": "ReflectedFunctionProvider", "ns": "UnityEditor.ShaderGraph.ProviderSystem",
                     "asm": "Unity.ShaderGraph.Editor"},
            "data": {"m_providerKey": key, "m_sourceAssetId": meta_guid(hlsl)}}]},
    }
    return node, slots, slot_ids


def load_template(path):
    txt = open(path, encoding="utf-8").read()
    return [json.loads(c) for c in re.split(r"\n\n(?=\{)", txt.strip())]


def reachable(objs, root_ids):
    by_id = {o["m_ObjectId"]: o for o in objs}
    keep, stack = set(), list(root_ids)
    while stack:
        i = stack.pop()
        if i in keep or i not in by_id:
            continue
        keep.add(i)
        stack.extend(re.findall(r'"m_Id": "([0-9a-f]{32})"', json.dumps(by_id[i])))
    return [o for o in objs if o["m_ObjectId"] in keep]


def build(sample, template):
    objs = [json.loads(json.dumps(o)) for o in template]
    graph = objs[0]
    by_id = {o["m_ObjectId"]: o for o in objs}
    blocks = {}
    for o in objs:
        if o["m_Type"].endswith(".BlockNode"):
            blocks[o["m_SerializedDescriptor"].split(".")[-1]] = o
    # URP target only (drop HDRP / other targets: they reference packages that are not installed)
    graph["m_ActiveTargets"] = [t for t in graph["m_ActiveTargets"]
                                if "Universal" in by_id[t["m_Id"]]["m_Type"]]
    graph["m_Properties"], graph["m_Keywords"], graph["m_Dropdowns"] = [], [], []
    graph["m_GroupDatas"], graph["m_StickyNoteDatas"] = [], []
    graph["m_Path"] = "GLSL Studies/Samples"
    for o in objs:
        if o["m_Type"].endswith(".CategoryData"):
            o["m_ChildObjectList"] = []
    graph["m_Nodes"] = [{"m_Id": b["m_ObjectId"]} for b in blocks.values()]
    # reset block inputs that the template drove with textures/properties
    for b in blocks.values():
        for s in b["m_Slots"]:
            slot = by_id[s["m_Id"]]
            name = b["m_SerializedDescriptor"].split(".")[-1]
            if name in sample["block_values"]:
                v = sample["block_values"][name]
                if isinstance(slot.get("m_Value"), dict) != isinstance(v, list):
                    raise SystemExit(f"{sample['graph']}: block value for {name} has the wrong shape")
                slot["m_Value"] = dict(zip("xyzw", v)) if isinstance(v, list) else v

    name = sample["graph"]
    new_objs, slot_maps = [], {}
    x = -1300.0
    for role, (hlsl, func) in sample["nodes"].items():
        node, slots, ids = provider_node(name, role, hlsl, func, x, -200.0, sample.get("values", {}).get(role))
        x += 450.0
        new_objs.append(node)
        new_objs.extend(slots)
        slot_maps[role] = (node["m_ObjectId"], ids)
        graph["m_Nodes"].append({"m_Id": node["m_ObjectId"]})

    edges = []
    for src, sp, dst, dp in sample["wires"]:
        s_node, s_ids = slot_maps[src]
        out_slot = s_ids[(sp, "out")]
        if dst.startswith("block:"):
            d_node, in_slot = blocks[dst[6:]]["m_ObjectId"], 0
        else:
            d_node, d_ids = slot_maps[dst]
            in_slot = d_ids[(dp, "in")]
        edges.append({"m_OutputSlot": {"m_Node": {"m_Id": s_node}, "m_SlotId": out_slot},
                      "m_InputSlot": {"m_Node": {"m_Id": d_node}, "m_SlotId": in_slot}})
    graph["m_Edges"] = edges

    all_objs = objs + new_objs
    roots = [graph["m_ObjectId"]]
    kept = reachable(all_objs, roots)
    graph_obj = kept[0]
    rest = sorted(kept[1:], key=lambda o: o["m_ObjectId"])
    return "\n\n".join(json.dumps(o, indent=4, ensure_ascii=False) for o in [graph_obj] + rest) + "\n\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--template", help="path to Shader Graph's 'Cross Pipeline/0_Lit Basic.shadergraph'")
    ap.add_argument("--only", help="comma-separated words; only graphs whose path contains one are written")
    a = ap.parse_args()
    template = a.template
    if not template:
        project = os.path.normpath(os.path.join(PACKAGE_ROOT, "..", ".."))
        hits = glob.glob(os.path.join(project, "Library", "PackageCache", "com.unity.shadergraph@*", "GraphTemplates",
                                      "Cross Pipeline", "0_Lit Basic.shadergraph"))
        if not hits:
            raise SystemExit("pass --template (Lit Basic graph template not found in Library/PackageCache)")
        template = hits[0]
    tmpl = load_template(template)
    only = [w for w in (a.only or "").split(",") if w]
    for sample in SAMPLES + load_specs():
        if only and not any(w in sample["graph"] for w in only):
            continue
        path = os.path.join(GRAPHS, sample["graph"])
        os.makedirs(os.path.dirname(path), exist_ok=True)
        text = build(sample, tmpl)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        print("wrote", os.path.relpath(path, PACKAGE_ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
