#!/usr/bin/env python3
"""Sync the generated HLSL library with the pinned glsl-studies submodule.

Usage (from anywhere):
    python sync.py                  # transpile the studies listed in studies.json, write report
    python sync.py --check          # same, but fail if any generated file would change
    python sync.py --survey         # try every lib study upstream, report which ones convert (writes nothing)
    python sync.py --probe FILE --collection sculpt --out OUT.hlsl   # transpile a parity probe

Standard library only. Output is deterministic for a given upstream commit.
"""

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from glsl2hlsl import TranspileError, Unit, transpile_unit  # noqa: E402
import params  # noqa: E402

SCRIPTS_ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))            # 01.Scripts/GlslStudies
PACKAGE_ROOT = os.path.normpath(os.path.join(SCRIPTS_ROOT, "..", ".."))    # Assets/ConfusedGameDevLibrary
UPSTREAM = os.path.join(SCRIPTS_ROOT, "Upstream~")
SHADERS = os.path.join(PACKAGE_ROOT, "02.Graphics", "GlslStudies", "Shaders")
GENERATED = os.path.join(SHADERS, "Generated")
CONFIG = os.path.join(HERE, "studies.json")
SHARED_ORDER = ["00_common", "00_fibre"]   # FR-2: collection shared code, in upstream assembly order


def rel(p, start=PACKAGE_ROOT):
    return os.path.relpath(p, start).replace("\\", "/")


def upstream_commit():
    try:
        return subprocess.check_output(["git", "-C", UPSTREAM, "rev-parse", "HEAD"], text=True).strip()
    except Exception:
        return "unknown"


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read().replace("\r\n", "\n")


def sha1(text):
    return hashlib.sha1(text.encode("utf-8")).hexdigest()


def ident(s):
    return re.sub(r"[^A-Za-z0-9_]", "_", s)


def study_name(stem):
    """'01_terrace' -> 'terrace', '01_stockinette_knit_loops' -> 'stockinette_knit_loops'."""
    return re.sub(r"^\d+_", "", stem)


# ----------------------------------------------------------------------------- collection index


class Collection:
    def __init__(self, name):
        self.name = name
        self.lib = os.path.join(UPSTREAM, name, "lib")
        self.files = sorted(f[:-5] for f in os.listdir(self.lib) if f.endswith(".glsl")) if os.path.isdir(self.lib) else []
        self.units = {}      # stem -> Unit (parsed)
        self.done = {}       # stem -> (lines, uses) once transpiled
        self.index = None    # name -> [stems defining it]
        self.struct_names = set()
        for stem in self.files:
            self.struct_names.update(re.findall(r"\bstruct\s+([A-Za-z_]\w*)", read(os.path.join(self.lib, stem + ".glsl"))))

    def unit(self, stem):
        if stem not in self.units:
            path = os.path.join(self.lib, stem + ".glsl")
            raw = read(path)
            try:
                src = params.apply(self.name, stem, raw)
            except params.ParamError as e:
                raise TranspileError(str(e), rel(path, UPSTREAM))
            shared = stem in SHARED_ORDER
            kind = "standalone" if re.search(r"\bvoid\s+main\s*\(", src) else "module"
            prefix = f"gs_{ident(self.name)}_" if shared else f"gs_{ident(self.name)}_{ident(study_name(stem))}_"
            u = Unit(rel(path, UPSTREAM), src, prefix, kind, self.struct_names if kind == "module" else ())
            u.stem = stem
            u.upstream_src = raw
            u.precise = f"{self.name}/{stem}" in load_config().get("precise", [])
            self.units[stem] = u
        return self.units[stem]

    def build_index(self):
        if self.index is None:
            self.index = {}
            for stem in self.files:
                try:
                    u = self.unit(stem)
                except TranspileError:
                    continue
                if u.kind != "module":
                    continue  # standalone studies are not libraries
                for n in u.defined_names():
                    self.index.setdefault(n, []).append(stem)
        return self.index

    def resolve(self, unit, name, err):
        """Pick the upstream file that defines `name` (shared files first)."""
        stems = [s for s in self.build_index().get(name, []) if s != getattr(unit, "stem", None)]
        shared = [s for s in SHARED_ORDER if s in stems]
        if shared:
            return shared[0]
        if len(stems) == 1:
            return stems[0]
        if not stems:
            raise err
        raise TranspileError(f"'{name}' is defined by several modules ({', '.join(stems)})", unit.path)

    def transpile_with_deps(self, unit, stack=()):
        """Transpile `unit`, adding upstream files on demand for every name it cannot resolve (FR-2)."""
        stem = getattr(unit, "stem", None)
        deps = []
        if unit.kind == "module" and stem not in SHARED_ORDER[:1] and "00_common" in self.files:
            deps.append("00_common")   # every module depends on the collection's common file
        if unit.kind == "standalone" and stem is not None:
            deps = []                  # standalone studies are complete fragment shaders
        while True:
            order = [s for s in SHARED_ORDER if s in deps] + [s for s in deps if s not in SHARED_ORDER]
            for d in order:
                self.transpile(d, stack + ((stem or unit.path),))
            try:
                lines, uses = transpile_unit(unit, [self.units[d] for d in order])
                unit.dep_stems = order
                return lines, uses
            except TranspileError as e:
                if not e.missing or (unit.kind == "standalone" and stem is not None):
                    raise
                pick = self.resolve(unit, e.missing, e)
                if pick in deps:
                    raise
                deps.append(pick)
                unit.structs, unit.funcs, unit.globals = {}, {}, {}

    def transpile(self, stem, stack=()):
        if stem in self.done:
            return self.done[stem]
        if stem in stack:
            raise TranspileError(f"circular dependency: {' -> '.join(stack + (stem,))}")
        u = self.unit(stem)
        self.done[stem] = self.transpile_with_deps(u, stack)
        return self.done[stem]


# ----------------------------------------------------------------------------- file emission


def file_text(coll, unit, lines, commit, include_lines):
    guard = f"GLSL_STUDIES_{ident(coll.name).upper()}_{ident(unit.stem).upper()}_INCLUDED"
    out = [
        "// <auto-generated>",
        "// Generated by the GLSL Studies transpiler (Tools~/transpiler). Do not edit: changes are overwritten",
        "// by Sync. Put hand-written code in Shaders/Nodes instead.",
        f"// Upstream: gokayfem/glsl-studies @ {commit}",
        f"// Source:   {unit.path}",
        f"// Source SHA-1: {sha1(unit.src)}",
        "// </auto-generated>",
        "//",
    ]
    out += [("// " + ln.lstrip("/ ").rstrip()) if not ln.lstrip().startswith("//") else ln.rstrip() for ln in unit.header]
    out += ["", f"#ifndef {guard}", f"#define {guard}", ""]
    out += include_lines
    out += [""]
    out += lines
    out += [f"#endif // {guard}", ""]
    # collapse runs of blank lines
    text, prev_blank = [], False
    for ln in out:
        blank = not ln.strip()
        if blank and prev_blank:
            continue
        text.append(ln)
        prev_blank = blank
    return "\n".join(text)


def includes_for(unit, from_dir):
    compat = os.path.join(SHADERS, "Compat", "GlslCompat.hlsl")
    inc = [f'#include "{os.path.relpath(compat, from_dir).replace(os.sep, "/")}"']
    for d in getattr(unit, "dep_stems", []):
        inc.append(f'#include "{d}.hlsl"')
    return inc


def write_if_changed(path, text, check, changed):
    old = read(path) if os.path.exists(path) else None
    if old == text:
        return
    changed.append(path)
    if check:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


# ----------------------------------------------------------------------------- commands


def load_config():
    with open(CONFIG, encoding="utf-8") as f:
        return json.load(f)


def upstream_catalog():
    """Every lib study upstream: key -> sha1 of its source."""
    cat = {}
    for c in sorted(os.listdir(UPSTREAM)):
        lib = os.path.join(UPSTREAM, c, "lib")
        if not os.path.isdir(lib):
            continue
        for f in sorted(os.listdir(lib)):
            if f.endswith(".glsl"):
                cat[f"{c}/{f[:-5]}"] = sha1(read(os.path.join(lib, f)))
    return cat


def cmd_sync(check):
    cfg = load_config()
    commit = upstream_commit()
    collections, changed, outputs = {}, [], {}
    errors = []
    for key in cfg["studies"] + cfg.get("scenes", []):
        cname, stem = key.split("/", 1)
        coll = collections.setdefault(cname, Collection(cname))
        try:
            coll.transpile(stem)
        except TranspileError as e:
            errors.append(f"{key}: {e}")
            continue
    for cname, coll in sorted(collections.items()):
        out_dir = os.path.join(GENERATED, cname)
        for stem, (lines, _uses) in sorted(coll.done.items()):
            u = coll.units[stem]
            path = os.path.join(out_dir, stem + ".hlsl")
            text = file_text(coll, u, lines, commit, includes_for(u, out_dir))
            write_if_changed(path, text, check, changed)
            outputs[f"{cname}/{stem}"] = {"source": u.path, "sha1": sha1(getattr(u, "upstream_src", u.src)), "output": rel(path, GENERATED),
                                          "kind": u.kind, "prefix": u.prefix, "deps": getattr(u, "dep_stems", [])}

    catalog = upstream_catalog()
    manifest_path = os.path.join(GENERATED, "manifest.json")
    old = json.loads(read(manifest_path)) if os.path.exists(manifest_path) else {}
    old_cat = old.get("catalog", {})
    report = sync_report(commit, old.get("upstreamCommit"), old_cat, catalog, outputs, errors)
    manifest = {"upstreamCommit": commit, "generated": outputs, "catalog": catalog}
    write_if_changed(manifest_path, json.dumps(manifest, indent=2, sort_keys=True) + "\n", check, changed)
    write_if_changed(os.path.join(GENERATED, "SyncReport.md"), report, check, changed)

    for p in changed:
        print(("would change: " if check else "wrote: ") + rel(p))
    for e in errors:
        print("ERROR " + e, file=sys.stderr)
    if errors:
        return 2
    if check and changed:
        return 1
    print(f"ok: {len(outputs)} files from upstream {commit[:7]}")
    return 0


def sync_report(commit, old_commit, old_cat, cat, outputs, errors):
    new = sorted(k for k in cat if k not in old_cat)
    removed = sorted(k for k in old_cat if k not in cat)
    changed = sorted(k for k in cat if k in old_cat and old_cat[k] != cat[k])
    lines = ["# GLSL Studies sync report", "",
             f"Upstream: `gokayfem/glsl-studies` @ `{commit}`" + (f" (previous `{old_commit}`)" if old_commit and old_commit != commit else ""),
             "", f"Upstream lib studies: {len(cat)}. Generated files: {len(outputs)}.", ""]
    if not old_cat:
        lines += ["First sync: no previous catalogue to compare against.", ""]
    else:
        for title, items in (("New studies", new), ("Changed studies", changed), ("Removed studies", removed)):
            lines.append(f"## {title} ({len(items)})")
            lines.append("")
            lines += [f"- `{k}`" + (" (generated here)" if k in outputs else "") for k in items] or ["None."]
            lines.append("")
    lines.append(f"## Errors ({len(errors)})")
    lines.append("")
    lines += [f"- {e}" for e in errors] or ["None."]
    lines.append("")
    return "\n".join(lines)


def cmd_survey():
    ok, fail = [], []
    for c in sorted(os.listdir(UPSTREAM)):
        if not os.path.isdir(os.path.join(UPSTREAM, c, "lib")):
            continue
        coll = Collection(c)
        for stem in coll.files:
            try:
                coll.transpile(stem)
                ok.append(f"{c}/{stem}")
            except TranspileError as e:
                fail.append((f"{c}/{stem}", str(e)))
            except Exception as e:  # parser bug: report, keep going
                fail.append((f"{c}/{stem}", f"INTERNAL {type(e).__name__}: {e}"))
    reasons = {}
    for k, e in fail:
        r = re.sub(r"^.*?:\d+: ", "", e)
        r = re.sub(r"'[^']*'", "'…'", r)
        reasons.setdefault(r, []).append(k)
    print(f"converted {len(ok)} / {len(ok) + len(fail)}")
    for r, ks in sorted(reasons.items(), key=lambda x: -len(x[1])):
        print(f"{len(ks):4d}  {r}   e.g. {ks[0]}")
    return 0


def cmd_probe(path, cname, out, name=None):
    """Transpile a parity probe (standalone GLSL) against a collection's generated library."""
    coll = Collection(cname)
    src = read(path)
    name = ident(name or os.path.splitext(os.path.basename(path))[0])
    u = Unit(os.path.basename(path), src, f"gsp_{name}_", "standalone", coll.struct_names)
    u.stem = None
    lines, _ = coll.transpile_with_deps(u)
    deps = u.dep_stems
    out_dir = os.path.dirname(os.path.abspath(out))
    inc = [f'#include "{os.path.relpath(os.path.join(SHADERS, "Compat", "GlslCompat.hlsl"), out_dir).replace(os.sep, "/")}"']
    for d in deps:
        inc.append(f'#include "{os.path.relpath(os.path.join(GENERATED, cname, d + ".hlsl"), out_dir).replace(os.sep, "/")}"')
    guard = f"GLSL_STUDIES_PROBE_{name.upper()}_INCLUDED"
    text = "\n".join(["// <auto-generated> parity probe, do not edit", f"#ifndef {guard}", f"#define {guard}", ""]
                     + inc + [""] + lines + [f"#endif // {guard}", ""])
    os.makedirs(out_dir, exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--survey", action="store_true")
    ap.add_argument("--probe")
    ap.add_argument("--collection")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    try:
        if a.survey:
            return cmd_survey()
        if a.probe:
            return cmd_probe(a.probe, a.collection, a.out)
        return cmd_sync(a.check)
    except TranspileError as e:
        print(f"ERROR {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
