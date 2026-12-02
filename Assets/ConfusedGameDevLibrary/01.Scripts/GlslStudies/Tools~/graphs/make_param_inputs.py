#!/usr/bin/env python3
"""Add the hand-picked study parameters (Tools~/transpiler/params) and a Time Speed to the Tier B node wrappers.

    python make_param_inputs.py            # update every node that has parameters or a time input
    python make_param_inputs.py --check    # exit 1 if a node is out of date

Idempotent: inputs this script added before (p_*, c_*, timeSpeed) are removed and written again, so the node
always matches params/<collection>.json. Everything else in a node is left alone. Re-run make_sample_graphs.py
afterwards so the sample materials expose the new inputs.
"""

import argparse
import glob
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.normpath(os.path.join(HERE, "..", "transpiler")))
import params  # noqa: E402
import sync  # noqa: E402

NODES = os.path.join(sync.SHADERS, "Nodes")
OURS = re.compile(r"\b(?:[pc]_\w+|timeSpeed)\b")


def srgb_to_linear(c):
    c = min(max(c, 0.0), 1.0)
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def fmt(x):
    return f"{x:.6g}"


def update(path, coll, stem):
    text = open(path, encoding="utf-8").read()
    m = re.search(r"UNITY_EXPORT_REFLECTION\s*\nvoid\s+\w+\(\s*\n(\s*)(.*?),\s*\n\s*out ", text, re.S)
    if not m:
        return None
    inputs = params.node_inputs(coll, stem)
    timed = re.search(r"\bfloat time\b", m.group(2)) is not None
    if not inputs and not timed:
        return None

    # 1. Remove what an earlier run added.
    lines = [l for l in text.split("\n")
             if not re.search(r'<paramhints name = "(?:[pc]_\w+|timeSpeed)"', l) and "_gsp_" not in l
             and "// study parameters" not in l]
    text = "\n".join(lines)
    text = re.sub(r",\s*float3? (?:[pc]_\w+|timeSpeed)\b", "", text)
    text = text.replace("time + timeSpeed * _TimeParameters.x", "time")

    prefix = re.search(r"\b(gs_\w+?_)mainImage\(", text).group(1)
    hints, sig, sets = [], [], []
    for name, ty, label, kind, value, rng, glob_name in inputs:
        if kind == "color":
            lin = ", ".join(fmt(srgb_to_linear(c)) for c in value)
            hints.append(f'/// <paramhints name = "{name}"><sg:DisplayName>{label}</sg:DisplayName>'
                         f"<sg:Default>{lin}</sg:Default></paramhints>")
            sets.append(f"    {prefix}{glob_name} = GlslStudies_LinearToSRGB({name});")
        else:
            r = f"<sg:Range>{fmt(rng[0])}, {fmt(rng[1])}</sg:Range>" if rng else ""
            hints.append(f'/// <paramhints name = "{name}"><sg:DisplayName>{label}</sg:DisplayName>{r}'
                         f"<sg:Default>{fmt(value[0])}</sg:Default></paramhints>")
            sets.append(f"    {prefix}{glob_name} = {name};")
        sig.append(f"{ty} {name}")
    if timed:
        hints.append('/// <paramhints name = "timeSpeed"><sg:DisplayName>Time Speed</sg:DisplayName>'
                     "<sg:Range>0, 4</sg:Range><sg:Default>0</sg:Default></paramhints>")
        sig.append("float timeSpeed")

    # 2. Hints go before Normal Strength's, inputs before normalStrength, assignments after the frame mapping.
    anchor = '/// <paramhints name = "normalStrength">'
    if anchor not in text or "float normalStrength" not in text:
        raise SystemExit(f"{path}: no normalStrength input to anchor on")
    text = text.replace(anchor, "\n".join(hints + [anchor]), 1)
    text = text.replace(", float normalStrength", "".join(", " + s for s in sig) + ", float normalStrength", 1)
    frame = re.search(r"\n(\s*)float2 fragCoord = GlslStudies_PatternFragCoord\([^\n]*\n", text)
    if sets:
        block = f"{frame.group(1)}// study parameters (Tools~/transpiler/params)\n" + "\n".join(sets) + "\n"
        text = text[:frame.end()] + block + text[frame.end():]
    if timed:
        text = re.sub(r"(mainImage\(fragCoord, float2\(res, res\), )time,", r"\1time + timeSpeed * _TimeParameters.x,",
                      text, count=1)
    return text


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args(argv)
    stale = 0
    for path in sorted(glob.glob(os.path.join(NODES, "*", "*.Node.hlsl"))):
        coll = os.path.basename(os.path.dirname(path))
        stem = os.path.basename(path)[:-len(".Node.hlsl")]
        new = update(path, coll, stem)
        if new is None or new == open(path, encoding="utf-8").read():
            continue
        stale += 1
        print(("out of date: " if a.check else "wrote: ") + f"{coll}/{stem}")
        if not a.check:
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write(new)
    print(f"{stale} node(s) {'out of date' if a.check else 'updated'}")
    return 1 if a.check and stale else 0


if __name__ == "__main__":
    sys.exit(main())
