"""Hand-picked study parameters (PRD FR-15): numbers and colours inside an upstream study, promoted to node inputs.

params/<collection>.json maps a study stem to a list of parameters:

    {"name": "barkColor",                  identifier, camelCase; becomes node input c_barkColor or p_barkColor
     "label": "Bark Colour",               Inspector / node slot name
     "in": "mix(vec3(0.47,0.35,0.26), vec3(0.88,0.855,0.775), smoothstep(0.05,0.75,v))",
                                            exact upstream text the value sits in (copied from Upstream~)
     "value": "vec3(0.88,0.855,0.775)",    the literal inside "in" to replace (default: all of "in")
     "count": 1,                            how many times "in" occurs upstream (default 1); every one is replaced
     "min": 0, "max": 1}                    slider range (floats only)

A "value" written vecN(...) with three components is a colour (node input c_<name>, float3, linear like every
Shader Graph colour); any other value is a float (p_<name>). Sync replaces the value with a global
gsp_<name> that starts at the upstream value, so the study renders as upstream until the input changes.
"""

import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
DIR = os.path.join(HERE, "params")
_cache = {}


class ParamError(Exception):
    pass


def load(collection):
    if collection not in _cache:
        path = os.path.join(DIR, collection + ".json")
        _cache[collection] = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
    return _cache[collection]


def numbers(text):
    return [float(x) for x in re.findall(r"[-+]?(?:\d+\.\d*|\.\d+|\d+)(?:[eE][-+]?\d+)?", text)]


def kind(p):
    """('color', [r, g, b]) or ('float', [v]) from the parameter's literal."""
    lit = p.get("value", p["in"]).strip()
    m = re.fullmatch(r"vec3\s*\((.*)\)", lit, re.S)
    if m:
        v = numbers(m.group(1))
        if len(v) == 1:
            v = v * 3
        if len(v) != 3:
            raise ParamError(f"{p['name']}: colour literal {lit!r} needs 1 or 3 numbers")
        return "color", v
    v = numbers(lit)
    if len(v) != 1 or not re.fullmatch(r"[-+]?[\d.eE+-]+", lit):
        raise ParamError(f"{p['name']}: {lit!r} is neither a number nor a vec3 colour")
    return "float", v


def apply(collection, stem, src):
    """Return src with the study's parameters promoted to globals (unchanged if it has none)."""
    plist = load(collection).get(stem)
    if not plist:
        return src
    decls, groups = [], {}
    for p in plist:
        if not re.fullmatch(r"[a-z][A-Za-z0-9]*", p.get("name", "")):
            raise ParamError(f"{collection}/{stem}: bad parameter name {p.get('name')!r}")
        ctx, lit = p["in"], p.get("value", p["in"])
        if lit not in ctx:
            raise ParamError(f"{collection}/{stem}: {p['name']}: value {lit!r} is not inside {ctx!r}")
        n = src.count(ctx)
        if n != p.get("count", 1):
            raise ParamError(f"{collection}/{stem}: {p['name']}: {ctx!r} occurs {n} time(s) upstream, "
                             f"expected {p.get('count', 1)}")
        groups.setdefault(ctx, []).append((lit, p))
        k, v = kind(p)
        var = "gsp_" + p["name"]
        if k == "color":
            decls.append(f"vec3 {var} = vec3({', '.join(repr(x) for x in v)});")
        else:
            decls.append(f"float {var} = {v[0]!r};")
    # Several parameters may share one snippet: rewrite each snippet once, left to right. A value that occurs
    # more than once in its snippet takes its first occurrence still unreplaced.
    for ctx, items in groups.items():
        new, pos = ctx, 0
        for lit, p in sorted(items, key=lambda it: ctx.find(it[0])):
            i = new.find(lit, pos)
            if i < 0:
                raise ParamError(f"{collection}/{stem}: {p['name']}: value {lit!r} overlaps another parameter in {ctx!r}")
            var = "gsp_" + p["name"]
            new = new[:i] + var + new[i + len(lit):]
            pos = i + len(var)
        src = src.replace(ctx, new)
    # Declare after the header (version, precision, uniforms, outputs) so the globals precede every use.
    lines = src.split("\n")
    at = 0
    for i, line in enumerate(lines):
        s = line.strip()
        if s.startswith(("#version", "precision", "uniform", "out ", "in ")) or s == "" or s.startswith("//"):
            if s and not s.startswith("//"):
                at = i + 1
            continue
        break
    return "\n".join(lines[:at] + ["// GLSL Studies parameters (Tools~/transpiler/params)"] + decls + lines[at:])


def node_inputs(collection, stem):
    """[(input name, hlsl type, label, kind, value list, (min, max) or None, global name)] for the node wrapper."""
    out = []
    for p in load(collection).get(stem, []) or []:
        k, v = kind(p)
        rng = (p["min"], p["max"]) if "min" in p and "max" in p else None
        out.append((("c_" if k == "color" else "p_") + p["name"], "float3" if k == "color" else "float",
                    p.get("label", p["name"]), k, v, rng, "gsp_" + p["name"]))
    return out


if __name__ == "__main__":
    # python params.py <collection>: check that collection's parameters apply and still transpile (writes nothing).
    import sys
    import sync
    coll = sys.argv[1]
    c = sync.Collection(coll)
    bad = 0
    for stem, plist in sorted(load(coll).items()):
        try:
            for name, ty, label, k, v, rng, g in node_inputs(coll, stem):
                if rng and not (min(rng) <= v[0] <= max(rng)):
                    raise ParamError(f"{name}: default {v[0]} outside {rng}")
            lines, _ = c.transpile(stem)
            missing = [p["name"] for p in plist if not any("gsp_" + p["name"] in l for l in lines)]
            if missing:
                raise ParamError(f"not used after transpiling: {missing}")
            print(f"ok   {stem}: {len(plist)} parameters")
        except (ParamError, sync.TranspileError) as e:
            bad += 1
            print(f"FAIL {stem}: {e}")
    sys.exit(1 if bad else 0)
