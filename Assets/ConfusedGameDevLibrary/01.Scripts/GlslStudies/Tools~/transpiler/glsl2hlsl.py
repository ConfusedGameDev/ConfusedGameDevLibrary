"""GLSL ES 3.00 -> HLSL transpiler for the glsl-studies library.

Standard library only. The transpiler parses each GLSL file into an AST, resolves
every name and expression type, and re-emits HLSL using the rules in the
GLSL Studies PRD. It never guesses: any construct it cannot
convert raises TranspileError with the file and line (FR-5).

Matrix convention: a GLSL matrix G (column-major) is emitted as the HLSL matrix
H = transpose(G) by keeping constructor arguments in upstream order. Products
therefore swap operands: G*v -> mul(v, H), v*G -> mul(H, v), A*B -> mul(B, A),
and G[i] (column i) is H[i] (row i).
"""

import re

# ----------------------------------------------------------------------------- errors


class TranspileError(Exception):
    def __init__(self, msg, path=None, line=None, missing=None):
        self.msg, self.path, self.line, self.missing = msg, path, line, missing
        loc = f"{path}:{line}: " if path else ""
        super().__init__(loc + msg)


# ----------------------------------------------------------------------------- lexer

_NUM = re.compile(r"0[xX][0-9a-fA-F]+[uU]?|(?:\d+\.\d*|\.\d+|\d+)(?:[eE][+-]?\d+)?[uUfF]?")
_IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
_OPS = ["<<=", ">>=", "++", "--", "<<", ">>", "<=", ">=", "==", "!=", "&&", "||", "^^",
        "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^="]
_SINGLE = set("+-*/%<>=!~&|^?:;,.(){}[]")


class Tok:
    __slots__ = ("kind", "text", "line")

    def __init__(self, kind, text, line):
        self.kind, self.text, self.line = kind, text, line

    def __repr__(self):
        return f"{self.kind}:{self.text}@{self.line}"


def lex(src, path):
    toks, i, line, n = [], 0, 1, len(src)
    at_line_start = True
    while i < n:
        c = src[i]
        if c == "\n":
            line += 1; i += 1; at_line_start = True; continue
        if c in " \t\r\f\v":
            i += 1; continue
        if c == "#" and at_line_start:
            j = src.find("\n", i)
            j = n if j < 0 else j
            text = src[i:j]
            while text.endswith("\\"):  # line continuation
                k = src.find("\n", j + 1)
                k = n if k < 0 else k
                text = text[:-1] + src[j + 1:k]
                line += 1
                j = k
            toks.append(Tok("pp", text.strip(), line))
            i = j; continue
        at_line_start = False
        if src.startswith("//", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            toks.append(Tok("comment", src[i:j], line))
            i = j; continue
        if src.startswith("/*", i):
            j = src.find("*/", i + 2)
            if j < 0:
                raise TranspileError("unterminated block comment", path, line)
            text = src[i:j + 2]
            toks.append(Tok("comment", text, line))
            line += text.count("\n")
            i = j + 2; continue
        m = _NUM.match(src, i)
        if m and (c.isdigit() or (c == "." and i + 1 < n and src[i + 1].isdigit())):
            toks.append(Tok("num", m.group(0), line)); i = m.end(); continue
        m = _IDENT.match(src, i)
        if m:
            toks.append(Tok("id", m.group(0), line)); i = m.end(); continue
        for op in _OPS:
            if src.startswith(op, i):
                toks.append(Tok("op", op, line)); i += len(op); break
        else:
            if c in _SINGLE:
                toks.append(Tok("op", c, line)); i += 1
            else:
                raise TranspileError(f"unexpected character {c!r}", path, line)
    toks.append(Tok("eof", "", line))
    return toks


# ----------------------------------------------------------------------------- macros

_DEFINE = re.compile(r"#\s*define\s+([A-Za-z_]\w*)(\(([^)]*)\))?\s*(.*)$", re.S)


def expand_macros(toks, path):
    """Expand `#define` macros that have a replacement list (object-like and function-like), and the
    default idiom `#ifndef X / #define X body / #endif`. Bare switches (`#define X`) and every other
    conditional are left in the token stream, where the Unit rejects them (FR-5)."""
    macros = {}

    def next_code(i):
        i += 1
        while i < len(toks) and toks[i].kind == "comment":
            i += 1
        return i

    def expand(seq, depth=0):
        if depth > 16:
            raise TranspileError("macro expansion is too deep (recursive macro?)", path, seq[0].line if seq else None)
        out, i = [], 0
        while i < len(seq):
            t = seq[i]
            if t.kind != "id" or t.text not in macros:
                out.append(t); i += 1; continue
            params, body = macros[t.text]
            if params is None:
                out.extend(expand([Tok(b.kind, b.text, t.line) for b in body], depth + 1)); i += 1; continue
            j = i + 1
            while j < len(seq) and seq[j].kind == "comment":
                j += 1
            if j >= len(seq) or seq[j].text != "(":
                out.append(t); i += 1; continue
            args, cur, lvl, j = [], [], 0, j + 1
            while True:
                if j >= len(seq) or seq[j].kind in ("eof", "pp"):
                    raise TranspileError(f"unterminated call of macro '{t.text}'", path, t.line)
                a = seq[j]
                if a.text in ("(", "["):
                    lvl += 1
                elif a.text in (")", "]"):
                    if lvl == 0 and a.text == ")":
                        break
                    lvl -= 1
                if a.text == "," and lvl == 0:
                    args.append(cur); cur = []
                elif a.kind != "comment":
                    cur.append(a)
                j += 1
            if cur or args:
                args.append(cur)
            if len(args) != len(params):
                raise TranspileError(f"macro '{t.text}' takes {len(params)} arguments", path, t.line)
            amap = dict(zip(params, args))
            sub = []
            for b in body:
                if b.kind == "id" and b.text in amap:
                    sub.extend(Tok(x.kind, x.text, t.line) for x in amap[b.text])
                else:
                    sub.append(Tok(b.kind, b.text, t.line))
            out.extend(expand(sub, depth + 1))
            i = j + 1
        return out

    out, skip_endif, i, pending = [], set(), 0, []
    while i < len(toks):
        t = toks[i]
        if t.kind != "pp":
            pending.append(t); i += 1; continue
        out.extend(expand(pending)); pending = []
        if i in skip_endif:
            i += 1; continue
        m = re.match(r"#\s*ifndef\s+([A-Za-z_]\w*)\s*$", t.text)
        if m and m.group(1) not in macros:
            j = next_code(i)
            k = next_code(j) if j < len(toks) else j
            dm = _DEFINE.match(toks[j].text) if j < len(toks) and toks[j].kind == "pp" else None
            if (dm and dm.group(1) == m.group(1) and k < len(toks) and toks[k].kind == "pp"
                    and re.match(r"#\s*endif\b", toks[k].text)):
                skip_endif.add(k)
                i += 1; continue
        m = _DEFINE.match(t.text)
        if m:
            body = [b for b in lex(m.group(4), path)[:-1] if b.kind != "comment"]
            if body:
                params = None if m.group(2) is None else [x.strip() for x in m.group(3).split(",") if x.strip()]
                macros[m.group(1)] = (params, body)
                i += 1; continue
        out.append(t); i += 1
    out.extend(expand(pending))
    return out


# ----------------------------------------------------------------------------- types


class Type:
    """kind: scalar | vec | mat | struct | void. base: float|int|uint|bool."""
    __slots__ = ("kind", "base", "n", "cols", "rows", "name", "arr")

    def __init__(self, kind, base=None, n=1, cols=0, rows=0, name=None, arr=None):
        self.kind, self.base, self.n, self.cols, self.rows, self.name, self.arr = kind, base, n, cols, rows, name, arr

    def elem(self):
        return Type(self.kind, self.base, self.n, self.cols, self.rows, self.name, None)

    def with_arr(self, arr):
        return Type(self.kind, self.base, self.n, self.cols, self.rows, self.name, arr)

    def key(self):
        return (self.kind, self.base, self.n, self.cols, self.rows, self.name, self.arr)

    def __eq__(self, o):
        return isinstance(o, Type) and self.key() == o.key()

    def __hash__(self):
        return hash(self.key())

    @property
    def is_num(self):
        return self.kind in ("scalar", "vec") and self.arr is None

    def __repr__(self):
        return glsl_type_name(self)


def scalar(b):
    return Type("scalar", b)


def vec(b, n):
    return scalar(b) if n == 1 else Type("vec", b, n)


def mat(c, r):
    return Type("mat", "float", cols=c, rows=r)


FLOAT, INT, UINT, BOOL, VOID = scalar("float"), scalar("int"), scalar("uint"), scalar("bool"), Type("void")

_VEC_PREFIX = {"": "float", "i": "int", "u": "uint", "b": "bool"}
BUILTIN_TYPES = {"float": FLOAT, "int": INT, "uint": UINT, "bool": BOOL, "void": VOID}
for _p, _b in _VEC_PREFIX.items():
    for _n in (2, 3, 4):
        BUILTIN_TYPES[f"{_p}vec{_n}"] = vec(_b, _n)
for _c in (2, 3, 4):
    BUILTIN_TYPES[f"mat{_c}"] = mat(_c, _c)
    for _r in (2, 3, 4):
        BUILTIN_TYPES[f"mat{_c}x{_r}"] = mat(_c, _r)


def glsl_type_name(t):
    if t.kind == "struct":
        s = t.name
    elif t.kind == "mat":
        s = f"mat{t.cols}" if t.cols == t.rows else f"mat{t.cols}x{t.rows}"
    elif t.kind == "vec":
        s = {"float": "", "int": "i", "uint": "u", "bool": "b"}[t.base] + f"vec{t.n}"
    else:
        s = t.base or t.kind
    return s + (f"[{t.arr}]" if t.arr is not None else "")


# ----------------------------------------------------------------------------- HLSL name rules

HLSL_RESERVED = set("""
AppendStructuredBuffer asm asm_fragment BlendState bool break Buffer ByteAddressBuffer case cbuffer centroid class
column_major compile compile_fragment CompileShader const continue ComputeShader ConsumeStructuredBuffer default
DepthStencilState DepthStencilView discard do double DomainShader dword else export extern false float for fxgroup
GeometryShader groupshared half Hullshader HullShader if in inline inout InputPatch int interface line lineadj linear
LineStream matrix min16float min10float min16int min12int min16uint namespace nointerpolation noperspective NULL out
OutputPatch packoffset pass pixelfragment PixelShader point PointStream precise RasterizerState RenderTargetView return
register row_major RWBuffer RWByteAddressBuffer RWStructuredBuffer RWTexture1D RWTexture1DArray RWTexture2D
RWTexture2DArray RWTexture3D sample sampler SamplerState SamplerComparisonState shared snorm stateblock
stateblock_state static string struct switch StructuredBuffer tbuffer technique technique10 technique11 texture
Texture1D Texture1DArray Texture2D Texture2DArray Texture2DMS Texture2DMSArray Texture3D TextureCube TextureCubeArray
true typedef triangle triangleadj TriangleStream uint uniform unorm unsigned vector vertexfragment VertexShader void
volatile while auto catch char const_cast delete dynamic_cast enum explicit friend goto long mutable new operator
private protected public reinterpret_cast short signed sizeof static_cast template this throw try typename union
using virtual this self
abs acos all AllMemoryBarrier any asdouble asfloat asin asint asuint atan atan2 ceil clamp clip cos cosh countbits
cross D3DCOLORtoUBYTE4 ddx ddx_coarse ddx_fine ddy ddy_coarse ddy_fine degrees determinant distance dot dst
EvaluateAttributeAtCentroid EvaluateAttributeAtSample EvaluateAttributeSnapped exp exp2 f16tof32 f32tof16 faceforward
firstbithigh firstbitlow floor fma fmod frac frexp fwidth isfinite isinf isnan ldexp length lerp lit log log10 log2 mad
max min modf msad4 mul noise normalize pow radians rcp reflect refract reversebits round rsqrt saturate sign sin
sincos sinh smoothstep sqrt step tan tanh tex1D tex1Dbias tex1Dgrad tex1Dlod tex1Dproj tex2D tex2Dbias tex2Dgrad
tex2Dlod tex2Dproj tex3D tex3Dbias tex3Dgrad tex3Dlod tex3Dproj texCUBE texCUBEbias texCUBEgrad texCUBElod
texCUBEproj transpose trunc
real real2 real3 real4 PI SAT TWO_PI FOUR_PI INV_PI INV_TWO_PI INV_FOUR_PI HALF_PI INV_HALF_PI LOG2_E INV_SQRT2
PI_DIV_FOUR FLT_INF FLT_EPS FLT_MIN FLT_MAX HALF_EPS HALF_MIN HALF_MAX HALF_MIN_SQRT INTRINSIC_BITFIELD_EXTRACT
""".split())
# float2..float4x4, int2.. etc. are also reserved as identifiers
for _b in ("float", "int", "uint", "bool", "half", "double", "min16float", "real"):
    for _n in (1, 2, 3, 4):
        HLSL_RESERVED.add(f"{_b}{_n}")
        for _m in (1, 2, 3, 4):
            HLSL_RESERVED.add(f"{_b}{_n}x{_m}")


def safe_local(name):
    """Rename a local / parameter / struct field that would clash in HLSL or with Unity macros."""
    if name in HLSL_RESERVED or (len(name) >= 2 and name.upper() == name and not name.isdigit()) or name.startswith("__"):
        return name + "_g"
    return name


def hlsl_type_name(t, structs):
    if t.kind == "struct":
        s = structs[t.name].hname
    elif t.kind == "mat":
        # GLSL matCxR (C columns, R rows) is emitted transposed: C rows, R columns.
        s = f"float{t.cols}x{t.rows}"
    elif t.kind == "vec":
        s = f"{t.base}{t.n}"
    else:
        s = t.base or "void"
    return s


# ----------------------------------------------------------------------------- AST


class Node:
    line = 0


class Num(Node):
    def __init__(self, text, line):
        self.text, self.line = text, line


class BoolLit(Node):
    def __init__(self, val, line):
        self.val, self.line = val, line


class Ident(Node):
    def __init__(self, name, line):
        self.name, self.line = name, line


class Call(Node):  # callee: name string (function or type), arr: array ctor size (or -1 unsized) / None
    def __init__(self, callee, args, line, arr=None):
        self.callee, self.args, self.line, self.arr = callee, args, line, arr


class Member(Node):
    def __init__(self, obj, field, line):
        self.obj, self.field, self.line = obj, field, line


class Index(Node):
    def __init__(self, obj, idx, line):
        self.obj, self.idx, self.line = obj, idx, line


class Unary(Node):
    def __init__(self, op, expr, line, postfix=False):
        self.op, self.expr, self.line, self.postfix = op, expr, line, postfix


class Binary(Node):
    def __init__(self, op, a, b, line):
        self.op, self.a, self.b, self.line = op, a, b, line


class Assign(Node):
    def __init__(self, op, target, value, line):
        self.op, self.target, self.value, self.line = op, target, value, line


class Ternary(Node):
    def __init__(self, cond, a, b, line):
        self.cond, self.a, self.b, self.line = cond, a, b, line


class Seq(Node):
    def __init__(self, items, line):
        self.items, self.line = items, line


# statements
class VarDecl(Node):  # one declarator
    def __init__(self, quals, type_, name, arr, init, line):
        self.quals, self.type, self.name, self.arr, self.init, self.line = quals, type_, name, arr, init, line


class DeclStmt(Node):
    def __init__(self, decls, line):
        self.decls, self.line = decls, line


class ExprStmt(Node):
    def __init__(self, expr, line):
        self.expr, self.line = expr, line


class Block(Node):
    def __init__(self, stmts, line):
        self.stmts, self.line = stmts, line


class If(Node):
    def __init__(self, cond, then, els, line):
        self.cond, self.then, self.els, self.line = cond, then, els, line


class For(Node):
    def __init__(self, init, cond, inc, body, line):
        self.init, self.cond, self.inc, self.body, self.line = init, cond, inc, body, line


class While(Node):
    def __init__(self, cond, body, line, do=False):
        self.cond, self.body, self.line, self.do = cond, body, line, do


class Jump(Node):  # return / break / continue
    def __init__(self, kind, expr, line):
        self.kind, self.expr, self.line = kind, expr, line


class Empty(Node):
    def __init__(self, line):
        self.line = line


# top level
class StructDef(Node):
    def __init__(self, name, fields, line, comments):
        self.name, self.fields, self.line, self.comments = name, fields, line, comments  # fields: [(Type, name)]


class Param:
    def __init__(self, qual, type_, name):
        self.qual, self.type, self.name = qual, type_, name


class FuncDef(Node):
    def __init__(self, ret, name, params, body, line, comments):
        self.ret, self.name, self.params, self.body, self.line, self.comments = ret, name, params, body, line, comments


class GlobalDecl(Node):
    def __init__(self, decls, line, comments):
        self.decls, self.line, self.comments = decls, line, comments


# ----------------------------------------------------------------------------- parser

_QUALS = {"const", "uniform", "in", "out", "inout", "highp", "mediump", "lowp", "flat", "smooth", "centroid",
          "invariant", "precise"}
_PREC = {"highp", "mediump", "lowp"}

_BINARY_PREC = [
    ("||",), ("^^",), ("&&",), ("|",), ("^",), ("&",), ("==", "!="), ("<", ">", "<=", ">="), ("<<", ">>"),
    ("+", "-"), ("*", "/", "%"),
]
_ASSIGN_OPS = {"=", "+=", "-=", "*=", "/=", "%=", "<<=", ">>=", "&=", "^=", "|="}


class Parser:
    def __init__(self, toks, path, extern_structs=()):
        self.all = toks
        self.path = path
        self.toks = [t for t in toks if t.kind != "comment"]
        self.pos = 0
        self.struct_names = set(extern_structs)
        self.header_comments = []
        # `const int NAME = <literal>` anywhere in the file: usable as an array size
        self.int_consts = {}
        ts = self.toks
        for i in range(len(ts) - 5):
            if (ts[i].text == "const" and ts[i + 1].text == "int" and ts[i + 2].kind == "id" and ts[i + 3].text == "="
                    and ts[i + 4].kind == "num" and ts[i + 4].text.isdigit() and ts[i + 5].text in (";", ",")):
                self.int_consts[ts[i + 2].text] = int(ts[i + 4].text)
        self.pp = []
        # comments indexed by line for attaching to top-level declarations
        self.comments_by_line = {}
        for t in toks:
            if t.kind == "comment":
                self.comments_by_line.setdefault(t.line, []).append(t.text)
        # comments before the first code token are the file header (kept separately by Unit)
        first_code = next((t.line for t in toks if t.kind not in ("comment", "pp")), 1)
        self._last_top_line = first_code - 1

    # helpers
    def peek(self, k=0):
        return self.toks[min(self.pos + k, len(self.toks) - 1)]

    def next(self):
        t = self.toks[self.pos]
        self.pos += 1
        return t

    def err(self, msg, tok=None):
        tok = tok or self.peek()
        raise TranspileError(msg, self.path, tok.line)

    def accept(self, text):
        if self.peek().text == text and self.peek().kind in ("op", "id"):
            return self.next()
        return None

    def expect(self, text):
        t = self.next()
        if t.text != text:
            self.err(f"expected '{text}' but found '{t.text or t.kind}'", t)
        return t

    def is_type_name(self, text):
        return text in BUILTIN_TYPES or text in self.struct_names

    def parse_type(self):
        t = self.next()
        if t.kind != "id" or not self.is_type_name(t.text):
            self.err(f"expected a type name, found '{t.text}'", t)
        if t.text in BUILTIN_TYPES:
            ty = BUILTIN_TYPES[t.text]
        else:
            ty = Type("struct", name=t.text)
        if self.peek().text == "[":  # vec3[4] name
            self.next()
            size = self.parse_array_size()
            ty = ty.with_arr(size)
        return ty

    def parse_array_size(self):
        if self.peek().text == "]":
            self.next()
            return -1
        t = self.next()
        if t.kind == "id" and t.text in self.int_consts:
            self.expect("]")
            return self.int_consts[t.text]
        if t.kind != "num" or not t.text.rstrip("uU").isdigit():
            self.err("array sizes must be integer literals or const int names defined in the same file", t)
        self.expect("]")
        return int(t.text.rstrip("uU"))

    def take_comments_before(self, line):
        out = []
        for ln in sorted(k for k in self.comments_by_line if self._last_top_line < k < line):
            out.extend(self.comments_by_line.pop(ln))
        return out

    # top level
    def parse_unit(self):
        items = []
        while self.peek().kind != "eof":
            t = self.peek()
            if t.kind == "pp":
                self.next()
                self.pp.append(t)
                continue
            if t.text == "precision":
                while self.next().text != ";":
                    pass
                continue
            if t.text == ";":
                self.next(); continue
            comments = self.take_comments_before(t.line)
            if t.text == "struct":
                items.append(self.parse_struct(comments))
            else:
                items.append(self.parse_external(comments))
            self._last_top_line = self.toks[self.pos - 1].line
        return items

    def parse_struct(self, comments):
        line = self.next().line
        name = self.next()
        if name.kind != "id":
            self.err("expected struct name", name)
        self.struct_names.add(name.text)
        self.expect("{")
        fields = []
        while not self.accept("}"):
            while self.peek().text in _PREC:
                self.next()
            ty = self.parse_type()
            while True:
                fname = self.next()
                if fname.kind != "id":
                    self.err("expected field name", fname)
                fty = ty
                if self.accept("["):
                    fty = ty.with_arr(self.parse_array_size())
                fields.append((fty, fname.text))
                if self.accept(","):
                    continue
                self.expect(";")
                break
        if self.peek().text != ";":
            self.err("struct declarators after '}' are not supported")
        self.next()
        return StructDef(name.text, fields, line, comments)

    def parse_quals(self):
        quals = []
        while self.peek().kind == "id" and self.peek().text in _QUALS:
            q = self.next().text
            if q not in _PREC:
                quals.append(q)
        if self.peek().text == "layout":
            self.err("layout qualifiers are not supported")
        return quals

    def parse_external(self, comments):
        line = self.peek().line
        quals = self.parse_quals()
        ty = self.parse_type()
        name = self.next()
        if name.kind != "id":
            self.err("expected a declaration name", name)
        if self.peek().text == "(":
            return self.parse_function(ty, name.text, line, comments, quals)
        decls = self.parse_declarators(quals, ty, name.text, line)
        return GlobalDecl(decls, line, comments)

    def parse_function(self, ret, name, line, comments, quals):
        if quals:
            self.err("qualifiers on a function return type are not supported")
        self.expect("(")
        params = []
        if self.peek().text == "void" and self.peek(1).text == ")":
            self.next()
        while not self.accept(")"):
            pq = self.parse_quals()
            qual = "in"
            for q in pq:
                if q in ("in", "out", "inout"):
                    qual = q
            pty = self.parse_type()
            pname = ""
            if self.peek().kind == "id":
                pname = self.next().text
            if self.accept("["):
                pty = pty.with_arr(self.parse_array_size())
            params.append(Param(qual, pty, pname))
            if not self.accept(","):
                self.expect(")")
                break
        if self.accept(";"):
            return FuncDef(ret, name, params, None, line, comments)  # prototype
        body = self.parse_block()
        return FuncDef(ret, name, params, body, line, comments)

    def parse_declarators(self, quals, ty, first_name, line):
        decls = []
        name = first_name
        while True:
            dty = ty
            if self.accept("["):
                dty = ty.with_arr(self.parse_array_size())
            init = None
            if self.accept("="):
                init = self.parse_assign()
            decls.append(VarDecl(quals, dty, name, dty.arr, init, line))
            if self.accept(","):
                t = self.next()
                if t.kind != "id":
                    self.err("expected a variable name", t)
                name = t.text
                continue
            self.expect(";")
            return decls

    # statements
    def parse_block(self):
        line = self.expect("{").line
        stmts = []
        while not self.accept("}"):
            if self.peek().kind == "eof":
                self.err("unexpected end of file in block")
            stmts.append(self.parse_stmt())
        return Block(stmts, line)

    def looks_like_decl(self):
        k = 0
        while self.peek(k).kind == "id" and self.peek(k).text in _QUALS:
            k += 1
        t = self.peek(k)
        if t.kind != "id" or not self.is_type_name(t.text):
            return False
        nxt = self.peek(k + 1)
        if nxt.kind == "id":
            return True
        if nxt.text == "[":  # vec3[2] a = ...
            j = k + 2
            while self.peek(j).text != "]" and self.peek(j).kind != "eof":
                j += 1
            return self.peek(j + 1).kind == "id"
        return False

    def parse_stmt(self):
        t = self.peek()
        if t.kind == "pp":
            self.err(f"preprocessor directive inside a function is not supported: {t.text}", t)
        if t.text == "{":
            return self.parse_block()
        if t.text == ";":
            self.next()
            return Empty(t.line)
        if t.kind == "id":
            kw = t.text
            if kw == "if":
                self.next(); self.expect("(")
                cond = self.parse_expr(); self.expect(")")
                then = self.parse_stmt()
                els = self.parse_stmt() if self.accept("else") else None
                return If(cond, then, els, t.line)
            if kw == "for":
                self.next(); self.expect("(")
                if self.accept(";"):
                    init = None
                elif self.looks_like_decl():
                    init = self.parse_decl_stmt()
                else:
                    init = ExprStmt(self.parse_expr(), t.line); self.expect(";")
                cond = None if self.peek().text == ";" else self.parse_expr()
                self.expect(";")
                inc = None if self.peek().text == ")" else self.parse_expr()
                self.expect(")")
                body = self.parse_stmt()
                return For(init, cond, inc, body, t.line)
            if kw == "while":
                self.next(); self.expect("(")
                cond = self.parse_expr(); self.expect(")")
                return While(cond, self.parse_stmt(), t.line)
            if kw == "do":
                self.next()
                body = self.parse_stmt()
                self.expect("while"); self.expect("(")
                cond = self.parse_expr(); self.expect(")"); self.expect(";")
                return While(cond, body, t.line, do=True)
            if kw in ("return", "break", "continue"):
                self.next()
                expr = None
                if kw == "return" and self.peek().text != ";":
                    expr = self.parse_expr()
                self.expect(";")
                return Jump(kw, expr, t.line)
            if kw in ("discard", "switch", "goto"):
                self.err(f"'{kw}' is not supported", t)
            if self.looks_like_decl():
                return self.parse_decl_stmt()
        e = self.parse_expr()
        self.expect(";")
        return ExprStmt(e, t.line)

    def parse_decl_stmt(self):
        line = self.peek().line
        quals = self.parse_quals()
        ty = self.parse_type()
        name = self.next()
        if name.kind != "id":
            self.err("expected a variable name", name)
        return DeclStmt(self.parse_declarators(quals, ty, name.text, line), line)

    # expressions
    def parse_expr(self):
        e = self.parse_assign()
        if self.peek().text == ",":
            items = [e]
            while self.accept(","):
                items.append(self.parse_assign())
            return Seq(items, e.line)
        return e

    def parse_assign(self):
        lhs = self.parse_ternary()
        t = self.peek()
        if t.kind == "op" and t.text in _ASSIGN_OPS:
            self.next()
            return Assign(t.text, lhs, self.parse_assign(), t.line)
        return lhs

    def parse_ternary(self):
        c = self.parse_binary(0)
        if self.peek().text == "?":
            line = self.next().line
            a = self.parse_assign()
            self.expect(":")
            b = self.parse_assign()
            return Ternary(c, a, b, line)
        return c

    def parse_binary(self, level):
        if level == len(_BINARY_PREC):
            return self.parse_unary()
        lhs = self.parse_binary(level + 1)
        while self.peek().kind == "op" and self.peek().text in _BINARY_PREC[level]:
            op = self.next()
            rhs = self.parse_binary(level + 1)
            lhs = Binary(op.text, lhs, rhs, op.line)
        return lhs

    def parse_unary(self):
        t = self.peek()
        if t.kind == "op" and t.text in ("+", "-", "!", "~", "++", "--"):
            self.next()
            return Unary(t.text, self.parse_unary(), t.line)
        return self.parse_postfix(self.parse_primary())

    def parse_postfix(self, e):
        while True:
            t = self.peek()
            if t.text == ".":
                self.next()
                f = self.next()
                if f.kind != "id":
                    self.err("expected a member name", f)
                if self.peek().text == "(":
                    self.err(f"method calls such as .{f.text}() are not supported", f)
                e = Member(e, f.text, f.line)
            elif t.text == "[":
                self.next()
                idx = self.parse_expr()
                self.expect("]")
                e = Index(e, idx, t.line)
            elif t.text in ("++", "--"):
                self.next()
                e = Unary(t.text, e, t.line, postfix=True)
            else:
                return e

    def parse_args(self):
        self.expect("(")
        args = []
        if self.accept(")"):
            return args
        if self.peek().text == "void" and self.peek(1).text == ")":
            self.next(); self.next()
            return args
        while True:
            args.append(self.parse_assign())
            if self.accept(")"):
                return args
            self.expect(",")

    def parse_primary(self):
        t = self.next()
        if t.kind == "num":
            return Num(t.text, t.line)
        if t.kind == "id":
            if t.text in ("true", "false"):
                return BoolLit(t.text == "true", t.line)
            if self.is_type_name(t.text) and self.peek().text == "[":
                self.next()
                size = self.parse_array_size()
                return Call(t.text, self.parse_args(), t.line, arr=size)
            if self.peek().text == "(":
                return Call(t.text, self.parse_args(), t.line)
            return Ident(t.text, t.line)
        if t.text == "(":
            e = self.parse_expr()
            self.expect(")")
            return e
        self.err(f"unexpected token '{t.text or t.kind}'", t)


# ----------------------------------------------------------------------------- symbols


class StructInfo:
    def __init__(self, name, hname, fields):
        self.name, self.hname, self.fields = name, hname, fields  # fields: list of (name, Type, hname)

    def field(self, name):
        for f in self.fields:
            if f[0] == name:
                return f
        return None


class FuncSig:
    def __init__(self, name, hname, ret, params, node=None):
        self.name, self.hname, self.ret, self.params, self.node = name, hname, ret, params, node
        # params: list of Param
        self.impure = False   # calling it has side effects visible to the caller
        self.gimpure = False  # it writes a global (transitively)

    def matches(self, arg_types):
        if len(arg_types) != len(self.params):
            return False
        return all(a == p.type for a, p in zip(arg_types, self.params))


class VarInfo:
    def __init__(self, name, hname, type_, kind, const=False):
        self.name, self.hname, self.type, self.kind, self.const = name, hname, type_, kind, const


# ----------------------------------------------------------------------------- builtins

_GEN_SAME = {
    "radians", "degrees", "sin", "cos", "tan", "asin", "acos", "sinh", "cosh", "tanh", "asinh", "acosh", "atanh",
    "exp", "log", "exp2", "log2", "sqrt", "inversesqrt", "abs", "sign", "floor", "trunc", "round", "ceil", "fract",
    "normalize", "dFdx", "dFdy", "fwidth",
}
_GEN_WIDEST = {"pow", "mod", "min", "max", "step", "smoothstep", "mix", "clamp", "atan"}
_RENAME = {
    "mix": "lerp", "fract": "frac", "inversesqrt": "rsqrt", "dFdx": "ddx", "dFdy": "ddy", "mod": "glsl_mod",
    "floatBitsToUint": "asuint", "floatBitsToInt": "asint", "uintBitsToFloat": "asfloat", "intBitsToFloat": "asfloat",
    "fma": "mad",
}
_COMPARE_FUNCS = {"lessThan": "<", "lessThanEqual": "<=", "greaterThan": ">", "greaterThanEqual": ">=",
                  "equal": "==", "notEqual": "!="}
_UNSUPPORTED = {"texture", "texture2D", "textureLod", "texelFetch", "textureSize", "textureGrad", "textureProj",
                "inverse", "outerProduct", "packHalf2x16", "unpackHalf2x16", "packUnorm2x16", "unpackUnorm2x16",
                "packSnorm2x16", "unpackSnorm2x16", "roundEven", "modf"}


def widest(types):
    best = types[0]
    for t in types:
        if t.kind == "vec" and (best.kind != "vec" or t.n > best.n):
            best = t
        if t.kind == "mat":
            best = t
    return best


# ----------------------------------------------------------------------------- emitter

_PREC_LEVEL = {  # C/HLSL precedence, higher binds tighter
    ",": 1, "=": 2, "?": 3, "||": 4, "&&": 5, "|": 6, "^": 7, "&": 8, "==": 9, "!=": 9,
    "<": 10, ">": 10, "<=": 10, ">=": 10, "<<": 11, ">>": 11, "+": 12, "-": 12, "*": 13, "/": 13, "%": 13,
    "unary": 14, "postfix": 15, "primary": 16,
}


class Out:
    """An emitted expression: HLSL text, its GLSL type and precedence level."""
    __slots__ = ("text", "type", "prec", "lvalue", "pure", "simple")

    def __init__(self, text, type_, prec, lvalue=False, pure=True, simple=False):
        self.text, self.type, self.prec, self.lvalue, self.pure, self.simple = text, type_, prec, lvalue, pure, simple


def wrap(o, min_prec):
    return o.text if o.prec >= min_prec else f"({o.text})"


class Unit:
    """One GLSL translation unit (a file) plus the external symbols visible to it."""

    def __init__(self, path, src, prefix, kind, extern_structs=()):
        self.path, self.src, self.prefix, self.kind = path, src, prefix, kind
        self.toks = expand_macros(lex(src, path), path)
        self.parser = Parser(self.toks, path, extern_structs)
        self.items = self.parser.parse_unit()
        for pp in self.parser.pp:
            if not (pp.text.startswith("#version") or pp.text.startswith("#extension")):
                raise TranspileError(f"preprocessor directive not supported: {pp.text}", path, pp.line)
        self.header = self._header_comments()
        # symbols defined here (filled by Transpiler.declare)
        self.structs, self.funcs, self.globals = {}, {}, {}

    def _header_comments(self):
        lines = []
        first_code = next((t.line for t in self.toks if t.kind not in ("comment", "pp")), 10 ** 9)
        for t in self.toks:
            if t.kind == "comment" and t.line < first_code:
                lines.extend(t.text.splitlines())
        return lines

    def defined_names(self):
        names = set()
        for it in self.items:
            if isinstance(it, StructDef):
                names.add(it.name)
            elif isinstance(it, FuncDef):
                names.add(it.name)
            elif isinstance(it, GlobalDecl):
                names.update(d.name for d in it.decls)
        return names

    def referenced_names(self):
        refs = set()
        for t in self.parser.toks:
            if t.kind == "id":
                refs.add(t.text)
        return refs


class Transpiler:
    """Transpiles one Unit, resolving free names against already transpiled dependency Units."""

    def __init__(self, unit, deps):
        self.u = unit
        self.deps = deps
        self.structs = {}
        self.funcs = {}
        self.globals = {}
        for d in deps:
            self.structs.update(d.structs)
            for k, v in d.funcs.items():
                self.funcs.setdefault(k, []).extend(v)
            self.globals.update(d.globals)
        self.scopes = []
        self.lines = []
        self.for_vars, self.in_for_init, self.pending_eq = {}, False, []
        self.indent = 0
        self.cur_func = None
        self.uses = set()  # 'compat' helpers used
        self.standalone_globals = {}  # gl_FragCoord etc.
        self.loop_has_break = []

    # ------------------------------------------------------------------ errors / names
    def err(self, msg, node, missing=None):
        raise TranspileError(msg, self.u.path, getattr(node, "line", None), missing)

    def hname_global(self, name):
        return f"{self.u.prefix}{name}"

    def lookup_var(self, name):
        for s in reversed(self.scopes):
            if name in s:
                return s[name]
        if name in self.globals:
            return self.globals[name]
        if name in self.standalone_globals:
            return self.standalone_globals[name]
        return None

    def declare_local(self, name, ty, kind, node, const=False):
        h = safe_local(name)
        # avoid clashes with any global/prefixed names (cannot happen: globals are prefixed)
        if kind == "local":
            # fxc leaks a for-loop variable into the enclosing scope: a later declaration of the same
            # name with another type (or outside a for) is a redefinition there. Rename the later one.
            fv = self.for_vars
            if h in fv and (not self.in_for_init or fv[h] != ty):
                n = 2
                while f"{h}_{n}" in fv or any(x.hname == f"{h}_{n}" for sc in self.scopes for x in sc.values()):
                    n += 1
                h = f"{h}_{n}"
            if self.in_for_init:
                fv[h] = ty
        v = VarInfo(name, h, ty, kind, const)
        self.scopes[-1][name] = v
        return v

    def resolve_type(self, ty, node):
        if ty.kind == "struct" and ty.name not in self.structs:
            self.err(f"unknown struct type '{ty.name}'", node, missing=ty.name)
        return ty

    # ------------------------------------------------------------------ output
    def emit(self, s=""):
        self.lines.append(("    " * self.indent + s) if s else "")

    # ------------------------------------------------------------------ declarations pass
    def declare(self):
        u = self.u
        for it in u.items:
            if isinstance(it, StructDef):
                fields = []
                for fty, fname in it.fields:
                    self.resolve_type(fty, it) if fty.kind != "struct" or fty.name in self.structs else None
                    fields.append((fname, fty, safe_local(fname)))
                info = StructInfo(it.name, self.hname_global(it.name), fields)
                self.structs[it.name] = info
                u.structs[it.name] = info
            elif isinstance(it, FuncDef):
                for p in it.params:
                    self.resolve_type(p.type, it)
                self.resolve_type(it.ret, it)
                lst = self.funcs.setdefault(it.name, [])
                existing = next((f for f in lst if f.matches([p.type for p in it.params])), None)
                if existing is not None:
                    if existing.node is not None and existing.node.body is None:
                        existing.node = it
                    elif it.body is not None and existing.node is not None and existing.node.body is not None:
                        self.err(f"function '{it.name}' is defined twice", it)
                    continue
                name = it.name
                hname = self.hname_global("main" if name == "main" else name)
                sig = FuncSig(name, hname, it.ret, it.params, it)
                lst.append(sig)
                u.funcs.setdefault(name, []).append(sig)
            elif isinstance(it, GlobalDecl):
                for d in it.decls:
                    self.resolve_type(d.type, it)
                    kind = "global"
                    if "uniform" in d.quals:
                        kind = "uniform"
                    elif "out" in d.quals:
                        kind = "out"
                    elif "in" in d.quals:
                        self.err("shader inputs ('in' globals) are not supported", it)
                    v = VarInfo(d.name, self.hname_global(d.name), d.type, kind, "const" in d.quals)
                    self.globals[d.name] = v
                    u.globals[d.name] = v

    # ------------------------------------------------------------------ purity (side effects)
    def compute_purity(self):
        """A call is impure if the function has out/inout params or writes a global (transitively).
        Writing only its own locals through another function's out params keeps a function pure."""
        sigs = [s for lst in self.u.funcs.values() for s in lst]
        changed = True
        while changed:
            changed = False
            for s in sigs:
                if s.gimpure or s.node is None or s.node.body is None:
                    continue
                if self._body_impure(s.node.body, {p.name for p in s.params}):
                    s.gimpure = True
                    changed = True
        for s in sigs:
            s.impure = s.gimpure or any(p.qual in ("out", "inout") for p in s.params)

    def _body_impure(self, node, params):
        found = [False]
        local_names = set(params)

        def visit(n):
            if found[0] or n is None:
                return
            if isinstance(n, VarDecl):
                local_names.add(n.name)
                visit(n.init)
                return
            if isinstance(n, Assign) or (isinstance(n, Unary) and n.op in ("++", "--")):
                tgt = n.target if isinstance(n, Assign) else n.expr
                root = tgt
                while isinstance(root, (Member, Index)):
                    root = root.obj
                if isinstance(root, Ident) and root.name not in local_names and root.name in self.globals:
                    found[0] = True
                    return
            if isinstance(n, Call):
                for s in self.funcs.get(n.callee, []):
                    if len(s.params) != len(n.args):
                        continue
                    if s.gimpure:
                        found[0] = True
                        return
                    for prm, arg in zip(s.params, n.args):
                        if prm.qual in ("out", "inout"):
                            root = arg
                            while isinstance(root, (Member, Index)):
                                root = root.obj
                            if isinstance(root, Ident) and root.name not in local_names and root.name in self.globals:
                                found[0] = True
                                return
            for v in vars(n).values():
                if isinstance(v, Node):
                    visit(v)
                elif isinstance(v, list):
                    for x in v:
                        if isinstance(x, Node):
                            visit(x)
                        elif isinstance(x, tuple):
                            for y in x:
                                if isinstance(y, Node):
                                    visit(y)

        visit(node)
        return found[0]

    # ------------------------------------------------------------------ top-level emit
    def run(self):
        self.declare()
        self.compute_purity()
        u = self.u
        if u.kind == "standalone":
            self.standalone_globals["gl_FragCoord"] = VarInfo("gl_FragCoord", self.hname_global("gl_FragCoord"),
                                                              vec("float", 4), "builtin")
            self.emit(f"static float4 {self.hname_global('gl_FragCoord')};")
        for it in u.items:
            for c in getattr(it, "comments", []) or []:
                for ln in c.splitlines():
                    self.emit(ln.rstrip() if ln.lstrip().startswith("//") else "// " + ln.strip().lstrip("/*").rstrip("*/"))
            if isinstance(it, StructDef):
                self.emit_struct(it)
            elif isinstance(it, FuncDef):
                self.emit_function(it)
            elif isinstance(it, GlobalDecl):
                self.emit_global(it)
        if u.kind == "standalone":
            self.emit_entry()
        return self.lines

    def emit_struct(self, sd):
        info = self.structs[sd.name]
        self.emit(f"struct {info.hname}")
        self.emit("{")
        for fname, fty, fh in info.fields:
            arr = f"[{fty.arr}]" if fty.arr is not None else ""
            self.emit(f"    {hlsl_type_name(fty.elem(), self.structs)} {fh}{arr};")
        self.emit("};")
        # constructor replacement (HLSL structs have no constructors)
        params = ", ".join(f"{hlsl_type_name(f[1].elem(), self.structs)} {f[2]}{'[%d]' % f[1].arr if f[1].arr is not None else ''}"
                           for f in info.fields)
        self.emit(f"{info.hname} make_{info.hname}({params})")
        self.emit("{")
        res = "r"
        while any(f[2] == res for f in info.fields):
            res += "_"
        self.emit(f"    {info.hname} {res};")
        for fname, fty, fh in info.fields:
            self.emit(f"    {res}.{fh} = {fh};")
        self.emit(f"    return {res};")
        self.emit("}")
        self.emit()

    def emit_global(self, gd):
        for d in gd.decls:
            v = self.globals[d.name]
            tname = hlsl_type_name(d.type.elem(), self.structs)
            arr = f"[{d.type.arr}]" if d.type.arr is not None and d.type.arr >= 0 else ""
            if v.kind in ("uniform", "out"):
                if d.init is not None:
                    self.err("initialised uniform/out globals are not supported", gd)
                self.emit(f"static {tname} {v.hname}{arr};   // upstream {'uniform' if v.kind == 'uniform' else 'output'} '{d.name}'")
                continue
            self.scopes.append({})
            init = ""
            if d.init is not None:
                init = " = " + self.emit_initializer(d.init, d.type, gd)
            elif v.const:
                self.err("const global without initializer", gd)
            self.scopes.pop()
            qual = "static const" if v.const else "static"
            self.emit(f"{qual} {tname} {v.hname}{arr}{init};")
        self.emit()

    def emit_initializer(self, init, ty, node):
        if ty.arr is not None:
            if not (isinstance(init, Call) and init.arr is not None):
                self.err("array initializers must be array constructors", node)
            el = ty.elem()
            parts = []
            for a in init.args:
                o = self.expr(a)
                parts.append(self.coerce(o, el, a).text)
            if ty.arr >= 0 and len(parts) != ty.arr:
                self.err("array constructor size mismatch", node)
            return "{ " + ", ".join(parts) + " }"
        o = self.expr(init)
        return self.coerce(o, ty, init).text

    def coerce(self, o, ty, node):
        if o.type != ty:
            self.err(f"type mismatch: expected {glsl_type_name(ty)} but found {glsl_type_name(o.type)}", node)
        return o

    def need_struct_eq(self, name):
        """Queue an `eq_<Struct>` helper (GLSL compares structs field by field; HLSL cannot)."""
        info = self.structs[name]
        if getattr(info, "eq_emitted", False):
            return
        info.eq_emitted = True
        terms = []
        for fname, fty, fh in info.fields:
            el = fty.elem() if fty.arr is not None else fty
            for sub in ([f"[{i}]" for i in range(fty.arr)] if fty.arr is not None else [""]):
                x, y = f"a.{fh}{sub}", f"b.{fh}{sub}"
                if el.kind == "struct":
                    self.need_struct_eq(el.name)
                    terms.append(f"eq_{self.structs[el.name].hname}({x}, {y})")
                elif el.kind == "scalar":
                    terms.append(f"{x} == {y}")
                else:
                    terms.append(f"all({x} == {y})")
        self.pending_eq += [f"bool eq_{info.hname}({info.hname} a, {info.hname} b)", "{",
                            "    return " + " && ".join(terms) + ";", "}", ""]

    def emit_function(self, fd):
        sig = next(s for s in self.funcs[fd.name] if s.matches([p.type for p in fd.params]))
        self.cur_func = sig
        fn_start = len(self.lines)
        self.pending_eq = []
        self.for_vars, self.in_for_init = {}, False
        try:
            self._emit_function(fd, sig)
        finally:
            if self.pending_eq:
                self.lines[fn_start:fn_start] = self.pending_eq
                self.pending_eq = []

    def _emit_function(self, fd, sig):
        self.precise_ret = (getattr(self.u, "precise", False) and fd.body is not None
                            and self._calls_hash(fd.body))
        ret = hlsl_type_name(fd.ret, self.structs)
        self.scopes.append({})
        params = []
        for p in fd.params:
            pname = p.name or f"unused{len(params)}"
            v = self.declare_local(pname, p.type, "param", fd)
            qual = "" if p.qual == "in" else p.qual + " "
            arr = f"[{p.type.arr}]" if p.type.arr is not None else ""
            params.append(f"{qual}{hlsl_type_name(p.type.elem(), self.structs)} {v.hname}{arr}")
        head = f"{ret} {sig.hname}({', '.join(params)})"
        if fd.body is None:
            self.emit(head + ";")
            self.scopes.pop()
            return
        if self.u.kind == "standalone" and fd.name == "main" and not fd.params:
            self.emit_scene_main(fd, head)
        else:
            self.emit(head)
            self.emit_block(fd.body, new_scope=False)
        self.scopes.pop()
        self.emit()
        self.cur_func = None

    # ------------------------------------------------------------------ scene hooks (Tier C)
    def _ray_scales(self, node, rd_name, out=None):
        """{name: count} of plain variables multiplied with `rd_name` (rd * x or x * rd) anywhere inside."""
        out = {} if out is None else out
        if isinstance(node, Binary) and node.op == "*":
            for a, b in ((node.a, node.b), (node.b, node.a)):
                if isinstance(a, Ident) and a.name == rd_name and isinstance(b, Ident):
                    out[b.name] = out.get(b.name, 0) + 1
        if isinstance(node, Node):
            for v in vars(node).values():
                for x in (v if isinstance(v, (list, tuple)) else [v]):
                    if isinstance(x, Node):
                        self._ray_scales(x, rd_name, out)
        return out

    def _assigns(self, node, name):
        """True if `node` declares-with-initialiser or assigns the plain variable `name` anywhere inside."""
        if isinstance(node, VarDecl):
            return node.name == name and node.init is not None
        if isinstance(node, Assign) and isinstance(node.target, Ident) and node.target.name == name:
            return True
        if isinstance(node, Assign) and isinstance(node.target, Member):
            o = node.target
            while isinstance(o, Member):
                o = o.obj
            if isinstance(o, Ident) and o.name == name:
                return True
        if isinstance(node, Call) and any(isinstance(a, Ident) and a.name == name for a in node.args):
            return True   # possibly an out parameter (setupCamera(mode, ro, ta, focal))
        if isinstance(node, Node):
            for v in vars(node).values():
                if isinstance(v, Node) and self._assigns(v, name):
                    return True
                if isinstance(v, (list, tuple)) and any(self._assigns(x, name) for x in v if isinstance(x, Node)):
                    return True
        return False

    def _has_return(self, node):
        if isinstance(node, Jump) and node.kind == "return":
            return True
        if isinstance(node, Node):
            for v in vars(node).values():
                if isinstance(v, Node) and self._has_return(v):
                    return True
                if isinstance(v, (list, tuple)) and any(self._has_return(x) for x in v if isinstance(x, Node)):
                    return True
        return False

    def emit_scene_main(self, fd, head):
        """main() of a standalone study, with hooks for hosting a raymarched study on a proxy mesh.

        Ray hook: if main() has top-level `vec3 ro` and `vec3 rd`, the host can replace the study's camera
        ray right after both are first set. Depth hook: if it also has top-level `float t` and `bool hit`
        and never returns early, their final values are exported. With the override off (the default) the
        function is exactly upstream's main()."""
        p = self.u.prefix
        stmts = fd.body.stmts
        top = {}
        for s in stmts:
            if isinstance(s, DeclStmt):
                for d in s.decls:
                    top.setdefault(d.name, d.type)
        v3 = vec("float", 3)
        ro_name = next((n for n in ("ro", "camPos", "rayOrigin") if top.get(n) == v3), None)
        rd_name = next((n for n in ("rd", "rayDir") if top.get(n) == v3), None)
        ray = ro_name is not None and rd_name is not None
        inject_at = -1
        if ray:
            first = {}
            for i, s in enumerate(stmts):
                for n in (ro_name, rd_name):
                    if n not in first and self._assigns(s, n):
                        first[n] = i
            if len(first) == 2:
                inject_at = max(first.values())
            else:
                ray = False
        # The hit distance is the float that scales the ray direction (`ro + rd * dist`). Studies that march in
        # a helper (`t = march(ro, rd)`) show no such product, so fall back to a float named `t`. A plain `t` is
        # not trusted when another float scales rd: Deep Water Swell uses `t` for time and `dist` for distance.
        scales = self._ray_scales(fd.body, rd_name) if ray else {}
        cands = sorted((n for n in scales if top.get(n) == FLOAT), key=lambda n: (-scales[n], n))
        t_name = cands[0] if cands else ("t" if top.get("t") == FLOAT else None)
        has_t = ray and t_name is not None and not self._has_return(fd.body)
        depth = has_t and (top.get("hit") == BOOL or top.get("tMax") == FLOAT)
        self.scene = {"ray": ray, "depth": depth}
        if ray:
            self.emit(f"static bool {p}gsRayOverride;   // set by {p}sceneImage: replace the study's camera ray")
            self.emit(f"static float3 {p}gsRo;")
            self.emit(f"static float3 {p}gsRd;")
            self.emit(f"static float {p}gsT;            // hit distance along the ray, -1 if the study does not report one")
            self.emit(f"static bool {p}gsHit;")
        self.emit(head)
        self.emit("{")
        self.indent += 1
        for i, s in enumerate(stmts):
            self.emit_stmt(s)
            if i == inject_at:
                ro, rd = self.lookup_var(ro_name).hname, self.lookup_var(rd_name).hname
                self.emit(f"if ({p}gsRayOverride)")
                self.emit("{")
                self.emit(f"    {ro} = {p}gsRo;")
                self.emit(f"    {rd} = {p}gsRd;")
                self.emit("}")
        if depth:
            self.emit(f"{p}gsT = {self.lookup_var(t_name).hname};")
            if top.get("hit") == BOOL:
                self.emit(f"{p}gsHit = {self.lookup_var('hit').hname};")
            else:
                self.emit(f"{p}gsHit = {self.lookup_var(t_name).hname} < {self.lookup_var('tMax').hname};")
        self.indent -= 1
        self.emit("}")

    def emit_entry(self):
        """Entry point for a standalone study: explicit fragCoord / resolution / time parameters."""
        p = self.u.prefix
        main = self.funcs.get("main")
        if not main:
            self.err("standalone study has no main()", None)
        lines = [f"void {p}mainImage(float2 fragCoord, float2 resolution, float time, out float4 fragColor)", "{",
                 f"    {p}gl_FragCoord = float4(fragCoord, 0.5, 1.0);"]
        for name, v in self.globals.items():
            if v.kind != "uniform" or v.hname not in (f"{p}{name}",):
                continue
            if name in ("uResolution", "iResolution"):
                if v.type == vec("float", 2):
                    lines.append(f"    {v.hname} = resolution;")
                elif v.type == vec("float", 3):
                    lines.append(f"    {v.hname} = float3(resolution, 1.0);")
            elif name in ("uTime", "iTime") and v.type == FLOAT:
                lines.append(f"    {v.hname} = time;")
        out = [v for v in self.globals.values() if v.kind == "out" and v.hname.startswith(p)]
        if len(out) != 1 or out[0].type != vec("float", 4):
            self.err("standalone study must declare exactly one 'out vec4' output", None)
        lines.append(f"    {p}main();")
        lines.append(f"    fragColor = {out[0].hname};")
        lines.append("}")
        scene = getattr(self, "scene", None) or {}
        if scene.get("ray"):
            lines += ["",
                      f"// gs-scene: ray{' depth' if scene.get('depth') else ''}",
                      f"// The study's picture along a host-supplied ray (study space, rd normalised). hitT is the distance",
                      f"// to the surface when `hit`; hitT < 0 means the study does not report depth.",
                      f"void {p}sceneImage(float3 ro, float3 rd, float2 fragCoord, float2 resolution, float time,",
                      f"    out float4 fragColor, out float hitT, out bool hit)", "{",
                      f"    {p}gsRayOverride = true;", f"    {p}gsRo = ro;", f"    {p}gsRd = rd;",
                      f"    {p}gsT = -1.0;", f"    {p}gsHit = false;",
                      f"    {p}mainImage(fragCoord, resolution, time, fragColor);",
                      f"    hitT = {p}gsT;", f"    hit = {p}gsHit;",
                      f"    {p}gsRayOverride = false;", "}"]
        for ln in lines:
            self.emit(ln)
        self.emit()

    # ------------------------------------------------------------------ statements
    def emit_block(self, blk, new_scope=True):
        self.emit("{")
        self.indent += 1
        if new_scope:
            self.scopes.append({})
        for s in blk.stmts:
            self.emit_stmt(s)
        if new_scope:
            self.scopes.pop()
        self.indent -= 1
        self.emit("}")

    def emit_sub(self, s):
        """Emit a statement used as a body (if/for/while): always as a block."""
        if isinstance(s, Block):
            self.emit_block(s)
        else:
            self.emit_block(Block([s], s.line))

    def decl_text(self, d, node):
        ty = d.type
        self.resolve_type(ty, node)
        tname = hlsl_type_name(ty.elem(), self.structs)
        init = ""
        if d.init is not None:
            init = " = " + self.emit_initializer(d.init, ty, node)
        elif "const" in d.quals:
            self.err("const local without initializer", node)
        elif ty.arr is None:
            init = f" = ({tname})0"  # GLSL leaves it undefined; HLSL warns about uninitialized use
        v = self.declare_local(d.name, ty, "local", node, "const" in d.quals)
        arr = f"[{ty.arr}]" if ty.arr is not None else ""
        const = "const " if "const" in d.quals else ""
        if (getattr(self.u, "precise", False) and not const and not self.in_for_init and d.init is not None
                and ty.arr is None and ty.kind in ("scalar", "vec") and ty.base == "float" and self._calls_hash(d.init)):
            const = "precise "
        return f"{const}{tname} {v.hname}{arr}{init}"

    def emit_stmt(self, s):
        if isinstance(s, Block):
            self.emit_block(s)
        elif isinstance(s, Empty):
            pass
        elif isinstance(s, DeclStmt):
            for d in s.decls:
                self.emit(self.decl_text(d, s) + ";")
        elif isinstance(s, ExprStmt):
            x = s.expr
            if isinstance(x, Assign) and x.op == "=" and isinstance(x.value, Call) and x.value.arr is not None:
                # `a = T[n](...)`: HLSL has no array constructor expression, assign element by element
                t = self.expr(x.target)
                if not t.lvalue or not t.pure or t.type.arr is None:
                    self.err("array constructor assigned to a non-array or complex target", s)
                if t.type.arr >= 0 and len(x.value.args) != t.type.arr:
                    self.err("array constructor size mismatch", s)
                el = t.type.elem()
                for i, a in enumerate(x.value.args):
                    self.emit(f"{t.text}[{i}] = {self.coerce(self.expr(a), el, a).text};")
            else:
                self.emit(self.stmt_expr(x) + ";")
        elif isinstance(s, If):
            c = self.expr(s.cond)
            if c.type != BOOL:
                self.err("if condition must be bool", s)
            self.emit(f"if ({c.text})")
            self.emit_sub(s.then)
            if s.els is not None:
                if isinstance(s.els, If):
                    # flatten else-if chains
                    self.emit("else")
                    self.emit_sub(s.els)
                else:
                    self.emit("else")
                    self.emit_sub(s.els)
        elif isinstance(s, For):
            self.scopes.append({})
            init = ""
            if isinstance(s.init, DeclStmt):
                self.in_for_init = True
                init = ", ".join(self.decl_text(d, s) if i == 0 else self.decl_text(d, s).split(" ", 1)[1]
                                 for i, d in enumerate(s.init.decls))
                self.in_for_init = False
            elif isinstance(s.init, ExprStmt):
                init = self.stmt_expr(s.init.expr)
            cond = ""
            if s.cond is not None:
                c = self.expr(s.cond)
                if c.type != BOOL:
                    self.err("for condition must be bool", s)
                cond = c.text
            inc = self.stmt_expr(s.inc) if s.inc is not None else ""
            attr = "[loop] " if self.loop_breaks(s.body) else ""
            sc = s.cond
            if (attr and self.u.kind == "standalone" and isinstance(sc, Binary) and sc.op == "<"
                    and isinstance(sc.a, Ident) and isinstance(sc.b, Num) and re.fullmatch(r"\d+", sc.b.text)
                    and int(sc.b.text) >= 24):
                # march loops: GS_STEPS is the identity unless a scene shader lowers it (quality levels)
                cond = f"{self.expr(sc.a).text} < GS_STEPS({sc.b.text})"
            self.emit(f"{attr}for ({init}; {cond}; {inc})")
            self.emit_sub(s.body)
            self.scopes.pop()
        elif isinstance(s, While):
            c = self.expr(s.cond)
            attr = "[loop] " if self.loop_breaks(s.body) else ""
            if s.do:
                self.emit(f"{attr}do")
                self.emit_sub(s.body)
                self.emit(f"while ({c.text});")
            else:
                self.emit(f"{attr}while ({c.text})")
                self.emit_sub(s.body)
        elif isinstance(s, Jump):
            if s.kind == "return":
                if s.expr is None:
                    self.emit("return;")
                else:
                    o = self.expr(s.expr)
                    self.coerce(o, self.cur_func.ret, s)
                    rt = self.cur_func.ret
                    if self.precise_ret and rt.kind in ("scalar", "vec") and rt.base == "float" and rt.arr is None:
                        # studies.json "precise": hashes are chaotic in the last bit, and `precise` stops
                        # the GPU driver refactoring them (fusing multiply-adds) differently per shader
                        self.emit("{")
                        self.emit(f"    precise {hlsl_type_name(rt, self.structs)} precise_ret_ = {o.text};")
                        self.emit("    return precise_ret_;")
                        self.emit("}")
                    else:
                        self.emit(f"return {o.text};")
            else:
                self.emit(f"{s.kind};")
        else:
            self.err(f"unsupported statement {type(s).__name__}", s)

    def _calls(self, node, name):
        if isinstance(node, Call) and node.callee == name:
            return True
        for v in vars(node).values():
            for x in (v if isinstance(v, list) else [v]):
                for y in (x if isinstance(x, tuple) else [x]):
                    if isinstance(y, Node) and self._calls(y, name):
                        return True
        return False

    def _calls_hash(self, node):
        """True if `node` calls fract() or a function that does (a hash or noise)."""
        if isinstance(node, Call):
            if node.callee == "fract":
                return True
            for sig in self.funcs.get(node.callee, []):
                if getattr(sig, "hashlike", None) is None:
                    sig.hashlike = False   # guards recursion
                    sig.hashlike = sig.node is not None and sig.node.body is not None and self._calls(sig.node.body, "fract")
                if sig.hashlike:
                    return True
        for v in vars(node).values():
            for x in (v if isinstance(v, list) else [v]):
                for y in (x if isinstance(x, tuple) else [x]):
                    if isinstance(y, Node) and self._calls_hash(y):
                        return True
        return False

    def loop_breaks(self, body):
        """True if `break` occurs in this loop (not inside a nested loop)."""
        def visit(n):
            if isinstance(n, Jump) and n.kind == "break":
                return True
            if isinstance(n, (For, While)):
                return False
            if isinstance(n, Block):
                return any(visit(x) for x in n.stmts)
            if isinstance(n, If):
                return visit(n.then) or (n.els is not None and visit(n.els))
            return False
        return visit(body)

    def stmt_expr(self, e):
        if isinstance(e, Seq):
            return ", ".join(self.stmt_expr(x) for x in e.items)
        return self.expr(e).text

    # ------------------------------------------------------------------ expressions
    def expr(self, e):
        m = getattr(self, "e_" + type(e).__name__, None)
        if m is None:
            self.err(f"unsupported expression {type(e).__name__}", e)
        return m(e)

    def e_Num(self, e):
        t = e.text
        if t[-1] in "fF" and not t.lower().startswith("0x"):
            t = t[:-1]
        if t[-1] in "uU":
            return Out(t, UINT, 16, simple=True)
        if t.lower().startswith("0x"):
            return Out(t, INT, 16, simple=True)
        if "." in t or "e" in t.lower():
            if t.startswith("."):
                t = "0" + t
            if t.endswith("."):
                t = t + "0"
            t = t.replace(".e", ".0e").replace(".E", ".0E")
            return Out(t, FLOAT, 16, simple=True)
        return Out(t, INT, 16, simple=True)

    def e_BoolLit(self, e):
        return Out("true" if e.val else "false", BOOL, 16, simple=True)

    def e_Ident(self, e):
        v = self.lookup_var(e.name)
        if v is None:
            self.err(f"unknown identifier '{e.name}'", e, missing=e.name)
        return Out(v.hname, v.type, 16, lvalue=not v.const, simple=True)

    def e_Seq(self, e):
        parts = [self.expr(x) for x in e.items]
        return Out(", ".join(p.text for p in parts), parts[-1].type, 1, pure=all(p.pure for p in parts))

    def e_Member(self, e):
        o = self.expr(e.obj)
        t = o.type
        if t.arr is not None:
            self.err("member access on an array (e.g. .length()) is not supported", e)
        if t.kind == "struct":
            f = self.structs[t.name].field(e.field)
            if f is None:
                self.err(f"struct {t.name} has no field '{e.field}'", e)
            return Out(f"{wrap(o, 15)}.{f[2]}", f[1], 15, lvalue=o.lvalue, pure=o.pure, simple=o.simple)
        if t.kind in ("vec", "scalar"):
            sw = e.field
            if not re.fullmatch(r"[xyzw]{1,4}|[rgba]{1,4}|[stpq]{1,4}", sw):
                self.err(f"invalid swizzle '.{sw}'", e)
            sw = sw.translate(str.maketrans("stpq", "xyzw"))
            if t.kind == "scalar":
                self.err("swizzling a scalar is not supported", e)
            idx = "xyzw" if sw[0] in "xyzw" else "rgba"
            if any(idx.index(c) >= t.n for c in sw):
                self.err(f"swizzle '.{e.field}' out of range for {glsl_type_name(t)}", e)
            lv = o.lvalue and len(set(sw)) == len(sw)
            return Out(f"{wrap(o, 15)}.{sw}", vec(t.base, len(sw)), 15, lvalue=lv, pure=o.pure, simple=o.simple)
        self.err(f"cannot access '.{e.field}' on {glsl_type_name(t)}", e)

    def e_Index(self, e):
        o = self.expr(e.obj)
        i = self.expr(e.idx)
        if i.type not in (INT, UINT):
            self.err("index must be int or uint", e)
        t = o.type
        if t.arr is not None:
            rt = t.elem()
        elif t.kind == "vec":
            rt = scalar(t.base)
        elif t.kind == "mat":
            rt = vec("float", t.rows)  # GLSL column == HLSL row of the transposed matrix
        else:
            self.err(f"cannot index {glsl_type_name(t)}", e)
        idx = i.text
        if (getattr(self, "ternary_depth", 0) > 0 and t.arr is not None and t.arr > 0
                and not isinstance(e.idx, Num)):
            # the unselected branch of a ternary still runs in HLSL; keep its index inside the array
            idx = f"clamp({i.text}, 0, {t.arr - 1})"
        return Out(f"{wrap(o, 15)}[{idx}]", rt, 15, lvalue=o.lvalue, pure=o.pure and i.pure,
                   simple=o.simple and i.simple)

    def e_Unary(self, e):
        o = self.expr(e.expr)
        t = o.type
        if e.op in ("++", "--"):
            if not o.lvalue:
                self.err(f"'{e.op}' needs an assignable operand", e)
            txt = f"{wrap(o, 15)}{e.op}" if e.postfix else f"{e.op}{wrap(o, 14)}"
            return Out(txt, t, 15 if e.postfix else 14, pure=False)
        if e.op == "!":
            if t != BOOL:
                self.err("'!' needs a bool operand", e)
        if e.op == "~" and t.base not in ("int", "uint"):
            self.err("'~' needs an integer operand", e)
        if e.op == "-" and o.text.startswith("-"):
            return Out(f"-({o.text})", t, 14, pure=o.pure)
        return Out(f"{e.op}{wrap(o, 14)}", t, 14, pure=o.pure)

    def binary_type(self, op, a, b, node):
        ta, tb = a.type, b.type
        if ta.arr is not None or tb.arr is not None:
            self.err("operators on arrays are not supported", node)
        if op in ("&&", "||", "^^"):
            if ta != BOOL or tb != BOOL:
                self.err(f"'{op}' needs bool operands", node)
            return BOOL
        if op in ("<", ">", "<=", ">="):
            if ta.kind != "scalar" or tb.kind != "scalar" or ta != tb:
                self.err(f"'{op}' needs matching scalar operands ({ta} vs {tb})", node)
            return BOOL
        if op in ("==", "!="):
            if ta != tb:
                self.err(f"'{op}' operand types differ ({ta} vs {tb})", node)
            if ta.arr is not None:
                self.err("array comparison is not supported", node)
            return BOOL
        # arithmetic / bitwise
        if ta.kind == "struct" or tb.kind == "struct":
            self.err(f"'{op}' on a struct", node)
        if ta.kind == "mat" or tb.kind == "mat":
            if op not in ("+", "-", "*", "/"):
                self.err(f"'{op}' on a matrix", node)
            if ta.kind == "mat" and tb.kind == "mat":
                if op == "*":
                    if ta.cols != tb.rows:
                        self.err("matrix product size mismatch", node)
                    return mat(tb.cols, ta.rows)
                if ta != tb:
                    self.err("matrix operand sizes differ", node)
                return ta
            m, other = (ta, tb) if ta.kind == "mat" else (tb, ta)
            if other == FLOAT:
                return m
            if op != "*" or other.kind != "vec" or other.base != "float":
                self.err(f"unsupported matrix operation {ta} {op} {tb}", node)
            if ta.kind == "mat":  # M * v
                if ta.cols != tb.n:
                    self.err("matrix * vector size mismatch", node)
                return vec("float", ta.rows)
            if tb.rows != ta.n:
                self.err("vector * matrix size mismatch", node)
            return vec("float", tb.cols)
        if ta.base != tb.base:
            if op in ("<<", ">>") and ta.base in ("int", "uint") and tb.base in ("int", "uint"):
                return ta
            self.err(f"'{op}' operand base types differ ({ta} vs {tb})", node)
        if op in ("%", "&", "|", "^", "<<", ">>") and ta.base not in ("int", "uint"):
            self.err(f"'{op}' needs integer operands", node)
        if ta.base == "bool":
            self.err(f"'{op}' on bool operands", node)
        if op in ("<<", ">>"):
            return ta
        if ta.kind == "vec" and tb.kind == "vec" and ta.n != tb.n:
            self.err(f"vector size mismatch ({ta} {op} {tb})", node)
        return ta if ta.kind == "vec" else tb

    def e_Binary(self, e):
        a, b = self.expr(e.a), self.expr(e.b)
        rt = self.binary_type(e.op, a, b, e)
        op = e.op
        pure = a.pure and b.pure
        if op in ("&&", "||") and not b.pure:
            self.err(f"'{op}' with side effects on the right-hand side would lose short-circuit evaluation", e)
        if op == "^^":
            return Out(f"{wrap(a, 10)} != {wrap(b, 10)}", BOOL, 9, pure=pure)
        if op in ("==", "!=") and a.type.kind == "struct":
            self.need_struct_eq(a.type.name)
            txt = f"eq_{self.structs[a.type.name].hname}({a.text}, {b.text})"
            return Out(txt if op == "==" else "!" + txt, BOOL, 15 if op == "==" else 14, pure=pure)
        if op in ("==", "!=") and a.type.kind in ("vec", "mat"):
            fn = "all" if op == "==" else "any"
            return Out(f"{fn}({wrap(a, 10)} {op} {wrap(b, 10)})", BOOL, 15, pure=pure)
        if op == "*" and (a.type.kind == "mat" or b.type.kind == "mat") and a.type != FLOAT and b.type != FLOAT:
            if a.type.kind == "mat" and b.type.kind == "mat":
                return Out(f"mul({b.text}, {a.text})", rt, 15, pure=pure)
            if a.type.kind == "mat":
                return Out(f"mul({b.text}, {a.text})", rt, 15, pure=pure)
            return Out(f"mul({b.text}, {a.text})", rt, 15, pure=pure)
        lvl = _PREC_LEVEL[op]
        return Out(f"{wrap(a, lvl)} {op} {wrap(b, lvl + 1)}", rt, lvl, pure=pure)

    def e_Ternary(self, e):
        c = self.expr(e.cond)
        # HLSL evaluates both branches: array reads inside them clamp their index (see e_Index)
        self.ternary_depth = getattr(self, "ternary_depth", 0) + 1
        a, b = self.expr(e.a), self.expr(e.b)
        self.ternary_depth -= 1
        if c.type != BOOL:
            self.err("ternary condition must be bool", e)
        if a.type != b.type:
            self.err(f"ternary branch types differ ({a.type} vs {b.type})", e)
        if a.type.kind == "struct" or a.type.arr is not None:
            self.err("ternary on structs/arrays is not supported in HLSL", e)
        if not (a.pure and b.pure):
            self.err("ternary with side effects would be evaluated eagerly in HLSL", e)
        return Out(f"{wrap(c, 4)} ? {wrap(a, 3)} : {wrap(b, 3)}", a.type, 3, pure=c.pure)

    def e_Assign(self, e):
        t = self.expr(e.target)
        if not t.lvalue:
            self.err("assignment to a non-assignable expression", e)
        v = self.expr(e.value)
        op = e.op
        if isinstance(e.target, Index) and not isinstance(e.target.idx, Num):
            # v[i] = x with a run-time i: fxc cannot address a vector component dynamically
            o, i = self.expr(e.target.obj), self.expr(e.target.idx)
            if o.type.kind == "vec" and o.type.arr is None and o.type.base == "float":
                if not (o.pure and i.pure):
                    self.err("vector component assignment with side effects in the target", e)
                if op == "=":
                    self.coerce(v, t.type, e)
                    val = v.text
                else:
                    if self.binary_type(op[:-1], t, v, e) != t.type:
                        self.err(f"compound assignment changes type ({t.type} {op} {v.type})", e)
                    val = f"{t.text} {op[:-1]} {wrap(v, 13)}"
                return Out(f"glsl_setc({o.text}, {i.text}, {val})", t.type, 15, pure=False)
        if op == "=":
            self.coerce(v, t.type, e)
            return Out(f"{t.text} = {v.text}", t.type, 2, pure=False)
        bop = op[:-1]
        rt = self.binary_type(bop, t, v, e)
        if rt != t.type:
            self.err(f"compound assignment changes type ({t.type} {op} {v.type})", e)
        if bop == "*" and (t.type.kind == "mat" or v.type.kind == "mat") and v.type != FLOAT:
            if not t.simple:
                self.err("matrix compound assignment to a complex target", e)
            return Out(f"{t.text} = mul({v.text}, {t.text})", t.type, 2, pure=False)
        return Out(f"{t.text} {op} {v.text}", t.type, 2, pure=False)

    # calls / constructors
    def e_Call(self, e):
        name = e.callee
        if e.arr is not None:
            self.err("array constructors are only supported as declaration initializers", e)
        args = [self.expr(a) for a in e.args]
        pure = all(a.pure for a in args)
        types = [a.type for a in args]
        if name in BUILTIN_TYPES:
            return self.construct(BUILTIN_TYPES[name], args, e)
        if name in self.structs:
            info = self.structs[name]
            if len(args) != len(info.fields):
                self.err(f"constructor {name} needs {len(info.fields)} arguments", e)
            for a, f, an in zip(args, info.fields, e.args):
                self.coerce(a, f[1], an)
            return Out(f"make_{info.hname}({', '.join(a.text for a in args)})", Type("struct", name=name), 15, pure=pure)
        if name in self.funcs:
            sig = next((s for s in self.funcs[name] if s.matches(types)), None)
            if sig is None:
                self.err(f"no overload of '{name}' takes ({', '.join(map(str, types))})", e)
            for a, p in zip(args, sig.params):
                if p.qual in ("out", "inout") and not a.lvalue:
                    self.err(f"argument for '{p.qual} {p.name}' must be assignable", e)
            return Out(f"{sig.hname}({', '.join(a.text for a in args)})", sig.ret, 15,
                       pure=pure and not sig.impure)
        return self.builtin(name, args, types, e)

    def construct(self, ty, args, e):
        tname = hlsl_type_name(ty, self.structs)
        if not args:
            self.err("empty constructor", e)
        for a in args:
            if a.type.kind == "struct" or a.type.arr is not None:
                self.err("constructor arguments must be scalars, vectors or matrices", e)
        pure = all(a.pure for a in args)
        if len(args) == 1:
            a = args[0]
            at = a.type
            if ty.kind == "scalar":
                if at.kind == "scalar":
                    if at == ty:
                        return a
                    return Out(f"{tname}({a.text})", ty, 15, pure=pure)
                if at.kind == "vec":
                    return Out(f"{tname}({wrap(a, 15)}.x)", ty, 15, pure=pure)
                self.err("scalar from matrix constructor", e)
            if ty.kind == "vec":
                if at.kind == "scalar":
                    return Out(f"(({tname}){wrap(a, 14)})", ty, 16, pure=pure)
                if at.kind == "vec":
                    if at.n == ty.n:
                        return a if at.base == ty.base else Out(f"{tname}({a.text})", ty, 15, pure=pure)
                    if at.n > ty.n:
                        sw = "xyzw"[:ty.n]
                        inner = f"{wrap(a, 15)}.{sw}"
                        return Out(inner if at.base == ty.base else f"{tname}({inner})", ty, 15, pure=pure)
                self.err(f"cannot construct {ty} from {at}", e)
            if ty.kind == "mat":
                if at.kind == "scalar" and at.base in ("float", "int", "uint"):
                    if ty.cols != ty.rows:
                        self.err("non-square diagonal matrix constructor", e)
                    self.uses.add("mat_diag")
                    arg = a.text if at == FLOAT else f"float({a.text})"
                    return Out(f"glsl_mat{ty.cols}({arg})", ty, 15, pure=pure)
                if at == ty:
                    return a
                self.err(f"matrix from {at} constructor is not supported", e)
        total = 0
        for a in args:
            at = a.type
            total += at.n if at.kind in ("scalar", "vec") else at.cols * at.rows
        need = ty.n if ty.kind == "vec" else ty.cols * ty.rows
        if ty.kind == "scalar" or total < need:
            self.err(f"wrong number of components for {ty}", e)
        if total > need:
            self.err(f"too many components for {ty} (truncating constructors are not supported)", e)
        if ty.kind == "mat":
            for a in args:
                if a.type.kind == "mat":
                    self.err("matrix arguments in a matrix constructor are not supported", e)
        return Out(f"{tname}({', '.join(a.text for a in args)})", ty, 15, pure=pure)

    def builtin(self, name, args, types, e):
        pure = all(a.pure for a in args)
        n = len(args)
        if name in _UNSUPPORTED:
            self.err(f"built-in '{name}' is not supported", e)
        if name in _COMPARE_FUNCS:
            if n != 2 or types[0] != types[1] or types[0].kind != "vec":
                self.err(f"bad arguments for {name}", e)
            return Out(f"({wrap(args[0], 10)} {_COMPARE_FUNCS[name]} {wrap(args[1], 10)})", vec("bool", types[0].n), 16,
                       pure=pure)
        if name == "not":
            return Out(f"(!{wrap(args[0], 14)})", types[0], 16, pure=pure)
        if name in ("any", "all"):
            return Out(f"{name}({args[0].text})", BOOL, 15, pure=pure)
        if name == "atan" and n == 2:
            return Out(f"atan2({args[0].text}, {args[1].text})", widest(types), 15, pure=pure)
        if name == "mod":
            self.uses.add("mod")
        hname = _RENAME.get(name, name)
        txt = f"{hname}({', '.join(a.text for a in args)})"
        for a in args:
            if a.type.kind in ("struct",) or a.type.arr is not None:
                self.err(f"bad argument to built-in {name}", e)
        if name in _GEN_SAME:
            if n != 1:
                self.err(f"{name} takes one argument", e)
            return Out(txt, types[0], 15, pure=pure)
        if name in _GEN_WIDEST:
            if name == "clamp":
                return Out(txt, types[0], 15, pure=pure)
            if name == "mix" and n == 3 and types[2] == BOOL:
                self.err("mix with a bool selector is not supported", e)
            return Out(txt, widest(types), 15, pure=pure)
        if name in ("length", "distance", "dot"):
            return Out(txt, FLOAT, 15, pure=pure)
        if name == "cross":
            return Out(txt, vec("float", 3), 15, pure=pure)
        if name in ("reflect", "refract"):
            return Out(txt, types[0], 15, pure=pure)
        if name == "faceforward":
            return Out(txt, types[0], 15, pure=pure)
        if name == "determinant":
            return Out(txt, FLOAT, 15, pure=pure)
        if name == "transpose":
            t = types[0]
            return Out(txt, mat(t.rows, t.cols), 15, pure=pure)
        if name == "matrixCompMult":
            return Out(f"({wrap(args[0], 13)} * {wrap(args[1], 14)})", types[0], 16, pure=pure)
        if name in ("isnan", "isinf"):
            t = types[0]
            return Out(txt, vec("bool", t.n) if t.kind == "vec" else BOOL, 15, pure=pure)
        if name in ("floatBitsToUint", "floatBitsToInt", "uintBitsToFloat", "intBitsToFloat"):
            b = {"floatBitsToUint": "uint", "floatBitsToInt": "int"}.get(name, "float")
            t = types[0]
            return Out(txt, vec(b, t.n) if t.kind == "vec" else scalar(b), 15, pure=pure)
        if name == "fma":
            return Out(txt, widest(types), 15, pure=pure)
        self.err(f"unknown function '{name}'", e, missing=name)


# ----------------------------------------------------------------------------- convenience


def transpile_unit(unit, deps):
    tr = Transpiler(unit, deps)
    lines = tr.run()
    # copy resolved symbols back so later units can depend on this one
    return lines, tr.uses
