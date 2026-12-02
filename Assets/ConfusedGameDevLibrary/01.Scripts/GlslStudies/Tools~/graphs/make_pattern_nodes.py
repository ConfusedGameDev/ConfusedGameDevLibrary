#!/usr/bin/env python3
"""Scaffold Tier B (flat-pattern) node wrappers and their sample specs.

    python make_pattern_nodes.py            # write wrappers and specs that do not exist yet
    python make_pattern_nodes.py --list     # show what would be written
    python make_pattern_nodes.py --force textiles/12_velvet   # rewrite the named ones

A Tier B study is a complete upstream fragment shader. Its node maps UV onto the study's frame and
returns the study's image: Color (linear), Height (luminance) and a Normal derived from that height.
Every standalone study in studies.json that has no wrapper gets one. Existing wrappers are never
touched without --force: once written they are hand-authored files (FR-6) and can be refined, as the
Stockinette pilot was.
"""

import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.normpath(os.path.join(HERE, "..", "transpiler")))
import sync  # noqa: E402

NODES = os.path.join(sync.SHADERS, "Nodes")
SPECS = os.path.join(HERE, "samples")

# Study-specific uniforms upstream documents: name -> (parameter, display name, min, max, default).
EXTRA = {
    "uOpen": ("open", "Open", -1.0, 1.0, 0.0),
    "uDilation": ("dilation", "Dilation", 0.0, 1.0, 0.0),
    "uPressure": ("pressure", "Pressure", -1.0, 1.0, 0.0),
}
SMALL = {"a", "an", "and", "the", "of", "on", "in", "at", "to", "with", "by", "for", "from", "into", "along",
         "around", "above", "behind", "between", "through", "over"}


def words(stem):
    return sync.study_name(stem).split("_")


def display_name(stem):
    w = words(stem)
    return " ".join(x if i and x in SMALL else x.capitalize() for i, x in enumerate(w))


def pascal(stem):
    return "".join(x.capitalize() for x in words(stem))


def tier_b_studies():
    out = []
    for key in sync.load_config()["studies"]:
        coll, stem = key.split("/")
        path = os.path.join(sync.UPSTREAM, coll, "lib", stem + ".glsl")
        src = sync.read(path)
        if re.search(r"\bvoid\s+main\s*\(", src):
            out.append((coll, stem, src))
    return out


def wrapper(coll, stem, src):
    prefix = f"gs_{sync.ident(coll)}_{sync.ident(sync.study_name(stem))}_"
    name, func = display_name(stem), f"GlslStudies_{coll.capitalize()}_{pascal(stem)}"
    uniforms = re.findall(r"^\s*uniform\s+float\s+(\w+)\s*;", src, re.M)
    unknown = [u for u in uniforms if u != "uTime" and u not in EXTRA]
    if unknown:
        raise SystemExit(f"{coll}/{stem}: uniform(s) {unknown} have no entry in EXTRA")
    timed = "uTime" in uniforms
    extras = [EXTRA[u] + (u,) for u in uniforms if u in EXTRA]
    terms = ", ".join(dict.fromkeys(["GLSL Studies"] + [w for w in words(stem) if w not in SMALL] + [coll]))

    hints = ['/// <paramhints name = "uv">', "///     <UV/>", "///     <Default>UV0</Default>", "/// </paramhints>",
             '/// <paramhints name = "scale"><sg:DisplayName>Scale</sg:DisplayName><sg:Default>1</sg:Default></paramhints>',
             '/// <paramhints name = "resolution"><sg:DisplayName>Resolution (0 = auto)</sg:DisplayName><sg:Default>0</sg:Default></paramhints>']
    params = ["float2 uv", "float scale", "float resolution"]
    sets = []
    if timed:
        hints.append('/// <paramhints name = "time"><sg:DisplayName>Time</sg:DisplayName><sg:Default>0</sg:Default></paramhints>')
        params.append("float time")
    for p, label, lo, hi, dflt, u in extras:
        hints.append(f'/// <paramhints name = "{p}"><sg:DisplayName>{label}</sg:DisplayName>'
                     f"<sg:Range>{lo:g}, {hi:g}</sg:Range><sg:Default>{dflt:g}</sg:Default></paramhints>")
        params.append(f"float {p}")
        sets.append(f"    {prefix}{u} = clamp({p}, {lo:.1f}, {hi:.1f});   // Shader Graph does not enforce slider ranges")
    hints += ['/// <paramhints name = "normalStrength"><sg:DisplayName>Normal Strength</sg:DisplayName><sg:Default>0.01</sg:Default></paramhints>',
              '/// <paramhints name = "color"><sg:DisplayName>Color</sg:DisplayName></paramhints>',
              '/// <paramhints name = "height"><sg:DisplayName>Height</sg:DisplayName></paramhints>',
              '/// <paramhints name = "normalTS"><sg:DisplayName>Normal (Tangent)</sg:DisplayName></paramhints>']
    params.append("float normalStrength")
    sig = ", ".join(params)
    lines = [
        f"// GLSL Studies: Shader Graph node for {coll}/{stem} (Tier B). Scaffolded by make_pattern_nodes.py, then hand-owned.",
        f"// Upstream: gokayfem/glsl-studies {coll}/lib/{stem}.glsl (MIT). See Third Party Notices.md.",
        "//",
        "// Tier B, image form: the node evaluates the study's whole main() with UV 0..1 mapped onto its frame, so Color",
        "// is the study's own shaded picture (its lighting, vignette and dither included) converted to linear.",
        "// Height is the picture's luminance and Normal is derived from that height: both are approximations.",
        "// Resolution is the frame size the study believes it renders at; it sets the study's own edge filtering.",
        "// 0 picks it from the pixel footprint of the surface.",
        '#include "ShaderApiReflectionSupport.hlsl"',
        f'#include "../../Generated/{coll}/{stem}.hlsl"',
        '#include "../GlslStudiesNodeCommon.hlsl"',
        "",
        "/// <funchints>",
        f"///     <sg:ProviderKey>cgd.glslstudies.{sync.ident(coll)}.{sync.ident(sync.study_name(stem))}</sg:ProviderKey>",
        f"///     <sg:DisplayName>{name}</sg:DisplayName>",
        f"///     <sg:SearchCategory>GLSL Studies/{coll.capitalize()}</sg:SearchCategory>",
        f"///     <sg:SearchName>{name}</sg:SearchName>",
        f"///     <sg:SearchTerms>{terms}</sg:SearchTerms>",
        f"///     <sg:Tooltip>{name} (glsl-studies {coll}/{stem}). The study's own picture mapped to UV 0..1: Color is pre-lit, Height is its luminance. Not tileable.</sg:Tooltip>",
        "/// </funchints>",
        *hints,
        "UNITY_EXPORT_REFLECTION",
        f"void {func}(",
        f"    {sig},",
        "    out float3 color, out float height, out float3 normalTS)",
        "{",
        "    float res;",
        "    float2 fragCoord = GlslStudies_PatternFragCoord(uv, scale, resolution, res);",
        *sets,
        "    float4 c;",
        f"    {prefix}mainImage(fragCoord, float2(res, res), {'time' if timed else '0.0'}, c);",
        "    color = GlslStudies_SRGBToLinear(c.rgb);",
        "    height = GlslStudies_Luminance(saturate(c.rgb));",
        "    normalTS = GlslStudies_NormalFromScreenHeight(uv, height, normalStrength);",
        "}",
        "",
    ]
    spec = {"graph": f"{coll}/{name} Sample", "function": func,
            "wires": {"color": "BaseColor", "normalTS": "NormalTS"},
            "blocks": {"Smoothness": 0.25, "Metallic": 0.0}, "values": {}}
    return "\n".join(lines), spec


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--force", nargs="*", default=[])
    a = ap.parse_args(argv)
    wrote = 0
    for coll, stem, src in tier_b_studies():
        node = os.path.join(NODES, coll, stem + ".Node.hlsl")
        spec_path = os.path.join(SPECS, coll, stem + ".json")
        forced = f"{coll}/{stem}" in a.force
        text, spec = wrapper(coll, stem, src)
        for path, body in ((node, text), (spec_path, json.dumps(spec, indent=2) + "\n")):
            if os.path.exists(path) and not forced:
                continue
            if path == spec_path and not forced and os.path.exists(node) and "Scaffolded by" not in open(node, encoding="utf-8").read():
                continue   # a hand-written node (the pilot) keeps its hand-written sample
            print(("would write " if a.list else "wrote ") + os.path.relpath(path, sync.PACKAGE_ROOT).replace(os.sep, "/"))
            wrote += 1
            if not a.list:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "w", encoding="utf-8", newline="\n") as f:
                    f.write(body)
    print(f"{wrote} file(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
