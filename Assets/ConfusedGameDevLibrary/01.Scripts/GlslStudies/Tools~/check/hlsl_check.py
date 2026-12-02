#!/usr/bin/env python3
"""Offline HLSL compile check with fxc (Windows SDK), no Unity needed.

    python hlsl_check.py                    # every Generated/*.hlsl and Nodes/*.Node.hlsl
    python hlsl_check.py sculpt/05_hammered # only files whose path contains one of the given words
    python hlsl_check.py --probe FILE.glsl --collection sculpt   # transpile a parity probe and compile it

Each file is compiled alone as a ps_5_0 pixel shader behind a stub main(), which type-checks every
function in it. A node wrapper's exported function is also called, so its whole body is code-generated
(this is what catches loops fxc cannot unroll). Unity is still the authority: this is a fast first gate.
Set FXC to the compiler path if it is not found.
"""

import argparse
import glob
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.normpath(os.path.join(HERE, "..", "transpiler")))
import sync  # noqa: E402

SHADERS = sync.SHADERS
COMPAT = os.path.join(SHADERS, "Compat", "GlslCompat.hlsl")
STUB_REFLECTION = "#ifndef UNITY_EXPORT_REFLECTION\n#define UNITY_EXPORT_REFLECTION\n#endif\n"


def find_fxc():
    env = os.environ.get("FXC")
    if env and os.path.exists(env):
        return env
    hits = sorted(glob.glob(r"C:\Program Files (x86)\Windows Kits\10\bin\*\x64\fxc.exe"))
    if hits:
        return hits[-1]
    raise SystemExit("fxc.exe not found: install the Windows SDK or set FXC")


def inc(path):
    return '#include "' + path.replace("\\", "/") + '"'


def exported_call(src):
    """A call to the first UNITY_EXPORT_REFLECTION function with dummy arguments, or ''."""
    m = re.search(r"UNITY_EXPORT_REFLECTION\s+void\s+(\w+)\s*\(([^)]*)\)", src, re.S)
    if not m:
        return ""
    decls, args = [], []
    for i, p in enumerate(x.strip() for x in m.group(2).split(",") if x.strip()):
        parts = p.split()
        is_out = parts[0] in ("out", "inout")
        ty = parts[1] if is_out or parts[0] == "in" else parts[0]
        if is_out:
            decls.append(f"    {ty} o{i};")
            args.append(f"o{i}")
        else:
            # inputs vary per pixel so nothing is constant-folded away
            n = {"float": 1, "float2": 2, "float3": 3, "float4": 4, "int": 1, "bool": 1}.get(ty)
            if n is None:
                raise SystemExit(f"unsupported parameter type in {m.group(1)}: {ty}")
            expr = {"int": "int(pos.x)", "bool": "(pos.x > 1.0)"}.get(ty, "pos." + "xyzw"[:n] if n > 1 else "pos.x")
            decls.append(f"    {ty} i{i} = {expr} * 0.001;" if ty.startswith("float") else f"    {ty} i{i} = {expr};")
            args.append(f"i{i}")
    outs = " + ".join(f"dot((float4)0 + float4({a}{', 0' * 0}), 1)" if False else f"length({a})" for a in args if a.startswith("o"))
    return "\n".join(decls + [f"    {m.group(1)}({', '.join(args)});", f"    return (float4)({outs or '0'});"])


def harness(path, tmp):
    src = open(path, encoding="utf-8").read()
    stub_dir = os.path.join(tmp, "stub")
    os.makedirs(stub_dir, exist_ok=True)
    with open(os.path.join(stub_dir, "ShaderApiReflectionSupport.hlsl"), "w") as f:
        f.write(STUB_REFLECTION)
    body = exported_call(src) or "    return 0;"
    text = "\n".join([inc(COMPAT), inc(os.path.abspath(path)),
                      "float4 main(float4 pos : SV_Position) : SV_Target", "{", body, "}", ""])
    h = os.path.join(tmp, "harness.hlsl")
    with open(h, "w", encoding="utf-8") as f:
        f.write(text)
    return h, stub_dir


def check(fxc, path, timeout):
    with tempfile.TemporaryDirectory(prefix="gs_fxc_") as tmp:
        h, stub_dir = harness(path, tmp)
        cmd = [fxc, "/nologo", "/T", "ps_5_0", "/E", "main", "/I", stub_dir, "/I", os.path.dirname(os.path.abspath(path)),
               "/Fo", os.path.join(tmp, "out.cso"), h]
        try:
            res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        except subprocess.TimeoutExpired:
            return False, f"TIMEOUT after {timeout}s (a loop fxc tries to unroll?)"
        msgs = [ln for ln in (res.stdout + res.stderr).splitlines() if "error" in ln or "warning X4" in ln and "error" in ln]
        return res.returncode == 0, "\n".join(msgs[:12])


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("filters", nargs="*")
    ap.add_argument("--probe")
    ap.add_argument("--collection")
    ap.add_argument("--timeout", type=int, default=300)
    a = ap.parse_args(argv)
    fxc = find_fxc()
    if a.probe:
        if not a.collection:
            raise SystemExit("--probe needs --collection")
        with tempfile.TemporaryDirectory(prefix="gs_probe_") as tmp:
            name = sync.ident(os.path.splitext(os.path.basename(a.probe))[0])
            out = os.path.join(tmp, name + ".probe.hlsl")
            sync.cmd_probe(a.probe, a.collection, out)
            with open(out, "a", encoding="utf-8") as f:
                f.write("\n#define UNITY_EXPORT_REFLECTION\nUNITY_EXPORT_REFLECTION void gs_probe_entry(float2 fragCoord, out float4 color)\n"
                        f"{{ gsp_{name}_mainImage(fragCoord * 1000.0, float2(512, 512), 0.0, color); }}\n")
            ok, msg = check(fxc, out, a.timeout)
            print(("ok   " if ok else "FAIL ") + a.probe + ("\n" + msg if msg and not ok else ""))
            return 0 if ok else 1
    files = sorted(glob.glob(os.path.join(SHADERS, "Generated", "*", "*.hlsl"))
                   + glob.glob(os.path.join(SHADERS, "Nodes", "*", "*.Node.hlsl")))
    files = [f for f in files if not a.filters or any(w.replace("\\", "/") in f.replace("\\", "/") for w in a.filters)]
    bad = 0
    for f in files:
        ok, msg = check(fxc, f, a.timeout)
        bad += not ok
        print(("ok   " if ok else "FAIL ") + os.path.relpath(f, SHADERS).replace(os.sep, "/") + ("\n" + msg if not ok else ""), flush=True)
    print(f"{len(files) - bad} / {len(files)} compile")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
