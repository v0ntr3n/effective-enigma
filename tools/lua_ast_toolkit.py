import argparse
import ctypes
import json
import mmap
import os
import re
import struct
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

KEYWORDS = {
    "and", "break", "do", "else", "elseif", "end", "false", "for",
    "function", "goto", "if", "in", "local", "nil", "not", "or",
    "repeat", "return", "then", "true", "until", "while",
}

UNARY_OPS = {"-", "not", "#"}

BINOP_PRECEDENCE: Dict[str, Tuple[int, int]] = {
    "or": (1, 1),
    "and": (2, 2),
    "<": (3, 3), ">": (3, 3), "<=": (3, 3), ">=": (3, 3), "~=": (3, 3), "==": (3, 3),
    "..": (5, 4),
    "+": (6, 6), "-": (6, 6),
    "*": (7, 7), "/": (7, 7), "%": (7, 7),
    "^": (10, 9),
}

UNARY_PRECEDENCE = 8


@dataclass
class Token:
    kind: str
    value: str
    start: int
    end: int
    line: int


class LuaSyntaxError(Exception):
    pass


def match_long_bracket(src: str, pos: int) -> Optional[Tuple[int, str]]:
    n = len(src)
    if pos >= n or src[pos] != "[":
        return None
    i = pos + 1
    eq_count = 0
    while i < n and src[i] == "=":
        eq_count += 1
        i += 1
    if i >= n or src[i] != "[":
        return None
    i += 1
    closing = "]" + ("=" * eq_count) + "]"
    close_idx = src.find(closing, i)
    if close_idx == -1:
        raise LuaSyntaxError(f"Unclosed long bracket starting at offset {pos}")
    end_pos = close_idx + len(closing)
    return end_pos, src[pos:end_pos]


def tokenize_lua(src: str, keep_comments: bool = False) -> List[Token]:
    pos = 1 if src.startswith("\ufeff") else 0
    n = len(src)
    line = 1
    tokens: List[Token] = []

    if pos < n and src.startswith("#!", pos):
        nl = src.find("\n", pos)
        if nl == -1:
            return [Token("EOF", "", n, n, line)]
        pos = nl + 1
        line += 1

    num_re = re.compile(
        r"(?:0[xX][0-9a-fA-F]+(?:\.[0-9a-fA-F]*)?(?:[pP][+-]?[0-9]+)?|(?:[0-9]+\.[0-9]*|\.[0-9]+|[0-9]+)(?:[eE][+-]?[0-9]+)?)(?:[uU]?[lL][lL]|[iI])?"
    )
    ident_re = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")

    while pos < n:
        ch = src[pos]
        if ch in " \t\r\f\v":
            pos += 1
            continue
        if ch == "\n":
            line += 1
            pos += 1
            continue

        if ch == "-" and pos + 1 < n and src[pos + 1] == "-":
            c_start = pos
            c_line = line
            lb = match_long_bracket(src, pos + 2)
            if lb is not None:
                end_pos, raw = lb
                line += raw.count("\n")
                if keep_comments:
                    tokens.append(Token("COMMENT", src[c_start:end_pos], c_start, end_pos, c_line))
                pos = end_pos
                continue
            nl = src.find("\n", pos + 2)
            end_pos = n if nl == -1 else nl
            if keep_comments:
                tokens.append(Token("COMMENT", src[c_start:end_pos], c_start, end_pos, c_line))
            pos = end_pos
            continue

        if ch == "[":
            lb = match_long_bracket(src, pos)
            if lb is not None:
                end_pos, raw = lb
                tokens.append(Token("STRING", raw, pos, end_pos, line))
                line += raw.count("\n")
                pos = end_pos
                continue

        if ch in ("'", '"'):
            quote = ch
            start = pos
            start_line = line
            pos += 1
            while pos < n:
                c = src[pos]
                if c == "\\":
                    pos += 1
                    if pos < n:
                        if src[pos] == "\n":
                            line += 1
                        elif src[pos] == "\r" and pos + 1 < n and src[pos + 1] == "\n":
                            pos += 1
                            line += 1
                        pos += 1
                    continue
                if c == quote:
                    pos += 1
                    break
                if c == "\n":
                    raise LuaSyntaxError(f"Unclosed string at line {start_line}")
                pos += 1
            else:
                raise LuaSyntaxError(f"Unclosed string at line {start_line}")
            tokens.append(Token("STRING", src[start:pos], start, pos, start_line))
            continue

        if ch.isdigit() or (ch == "." and pos + 1 < n and src[pos + 1].isdigit()):
            m = num_re.match(src, pos)
            if m:
                val = m.group(0)
                tokens.append(Token("NUMBER", val, pos, m.end(), line))
                pos = m.end()
                continue

        if ch.isalpha() or ch == "_":
            m = ident_re.match(src, pos)
            if m:
                val = m.group(0)
                kind = "KEYWORD" if val in KEYWORDS else "NAME"
                tokens.append(Token(kind, val, pos, m.end(), line))
                pos = m.end()
                continue

        three = src[pos:pos + 3]
        if three == "...":
            tokens.append(Token("SYMBOL", "...", pos, pos + 3, line))
            pos += 3
            continue

        two = src[pos:pos + 2]
        if two in ("..", "==", "~=", "<=", ">=", "::"):
            tokens.append(Token("SYMBOL", two, pos, pos + 2, line))
            pos += 2
            continue

        if ch in "+-*/%^#=<>();{},.[]:":
            tokens.append(Token("SYMBOL", ch, pos, pos + 1, line))
            pos += 1
            continue

        raise LuaSyntaxError(f"Unexpected character {ch!r} at line {line} offset {pos}")

    tokens.append(Token("EOF", "", n, n, line))
    return tokens


@dataclass
class Node:
    kind: str
    t_start: int
    t_end: int
    data: Dict[str, Any] = field(default_factory=dict)


class LuaParser:
    def __init__(self, tokens: List[Token], filename: str = "<chunk>"):
        self.tokens = tokens
        self.pos = 0
        self.filename = filename

    def cur(self) -> Token:
        return self.tokens[self.pos]

    def peek(self, offset: int = 1) -> Token:
        idx = min(self.pos + offset, len(self.tokens) - 1)
        return self.tokens[idx]

    def at(self, kind: str, val: Optional[str] = None) -> bool:
        t = self.tokens[self.pos]
        if t.kind != kind:
            return False
        if val is not None and t.value != val:
            return False
        return True

    def eat(self, kind: Optional[str] = None, val: Optional[str] = None) -> Token:
        t = self.tokens[self.pos]
        if kind is not None and t.kind != kind:
            raise LuaSyntaxError(f"{self.filename}:{t.line}: expected {kind} {val or ''}, got {t.kind} {t.value!r}")
        if val is not None and t.value != val:
            raise LuaSyntaxError(f"{self.filename}:{t.line}: expected {val!r}, got {t.value!r}")
        self.pos += 1
        return t

    def is_block_follow(self) -> bool:
        t = self.cur()
        return t.kind == "EOF" or (t.kind == "KEYWORD" and t.value in ("else", "elseif", "end", "until"))

    def parse_chunk(self) -> Node:
        b = self.parse_block()
        self.eat("EOF")
        return b

    def parse_block(self) -> Node:
        start = self.pos
        stmts: List[Node] = []
        while not self.is_block_follow():
            if self.at("SYMBOL", ";"):
                self.pos += 1
                continue
            t = self.cur()
            if t.kind == "KEYWORD" and t.value == "return":
                stmts.append(self.parse_return())
                while self.at("SYMBOL", ";"):
                    self.pos += 1
                break
            if t.kind == "KEYWORD" and t.value == "break":
                s = self.pos
                self.pos += 1
                stmts.append(Node("Break", s, self.pos))
                while self.at("SYMBOL", ";"):
                    self.pos += 1
                continue
            stmts.append(self.parse_stat())
        return Node("Block", start, self.pos, {"stmts": stmts})

    def parse_return(self) -> Node:
        start = self.pos
        self.eat("KEYWORD", "return")
        exprs: List[Node] = []
        if not self.is_block_follow() and not self.at("SYMBOL", ";"):
            exprs = self.parse_explist()
        return Node("Return", start, self.pos, {"exprs": exprs})

    def parse_stat(self) -> Node:
        t = self.cur()
        start = self.pos
        if t.kind == "KEYWORD":
            v = t.value
            if v == "if":
                return self.parse_if()
            if v == "while":
                self.pos += 1
                cond = self.parse_expr()
                self.eat("KEYWORD", "do")
                body = self.parse_block()
                self.eat("KEYWORD", "end")
                return Node("While", start, self.pos, {"cond": cond, "body": body})
            if v == "do":
                self.pos += 1
                body = self.parse_block()
                self.eat("KEYWORD", "end")
                return Node("Do", start, self.pos, {"body": body})
            if v == "for":
                return self.parse_for()
            if v == "repeat":
                self.pos += 1
                body = self.parse_block()
                self.eat("KEYWORD", "until")
                cond = self.parse_expr()
                return Node("Repeat", start, self.pos, {"body": body, "cond": cond})
            if v == "function":
                return self.parse_func_stat()
            if v == "local":
                return self.parse_local()
            if v == "goto":
                self.pos += 1
                lbl = self.eat("NAME").value
                return Node("Goto", start, self.pos, {"label": lbl})

        if self.at("SYMBOL", "::"):
            self.pos += 1
            lbl_tok = self.cur()
            if lbl_tok.kind in ("NAME", "KEYWORD"):
                self.pos += 1
            else:
                raise LuaSyntaxError(f"{self.filename}:{lbl_tok.line}: expected label name")
            self.eat("SYMBOL", "::")
            return Node("Label", start, self.pos, {"label": lbl_tok.value})

        first = self.parse_suffixed_expr()
        if self.at("SYMBOL", "=") or self.at("SYMBOL", ","):
            targets = [first]
            while self.at("SYMBOL", ","):
                self.pos += 1
                targets.append(self.parse_suffixed_expr())
            self.eat("SYMBOL", "=")
            values = self.parse_explist()
            return Node("Assign", start, self.pos, {"targets": targets, "values": values})

        if first.kind not in ("Call", "MethodCall"):
            raise LuaSyntaxError(f"{self.filename}:{t.line}: syntax error near {t.value!r}")
        return Node("CallStmt", start, self.pos, {"call": first})

    def parse_if(self) -> Node:
        start = self.pos
        self.eat("KEYWORD", "if")
        branches: List[Tuple[Node, Node]] = []
        cond = self.parse_expr()
        self.eat("KEYWORD", "then")
        body = self.parse_block()
        branches.append((cond, body))
        while self.at("KEYWORD", "elseif"):
            self.pos += 1
            c2 = self.parse_expr()
            self.eat("KEYWORD", "then")
            b2 = self.parse_block()
            branches.append((c2, b2))
        else_body: Optional[Node] = None
        if self.at("KEYWORD", "else"):
            self.pos += 1
            else_body = self.parse_block()
        self.eat("KEYWORD", "end")
        return Node("If", start, self.pos, {"branches": branches, "else_body": else_body})

    def parse_for(self) -> Node:
        start = self.pos
        self.eat("KEYWORD", "for")
        first_name = self.eat("NAME").value
        if self.at("SYMBOL", "="):
            self.pos += 1
            e1 = self.parse_expr()
            self.eat("SYMBOL", ",")
            e2 = self.parse_expr()
            e3 = None
            if self.at("SYMBOL", ","):
                self.pos += 1
                e3 = self.parse_expr()
            self.eat("KEYWORD", "do")
            body = self.parse_block()
            self.eat("KEYWORD", "end")
            return Node("NumericFor", start, self.pos, {"var": first_name, "start": e1, "stop": e2, "step": e3, "body": body})
        names = [first_name]
        while self.at("SYMBOL", ","):
            self.pos += 1
            names.append(self.eat("NAME").value)
        self.eat("KEYWORD", "in")
        iters = self.parse_explist()
        self.eat("KEYWORD", "do")
        body = self.parse_block()
        self.eat("KEYWORD", "end")
        return Node("GenericFor", start, self.pos, {"vars": names, "iters": iters, "body": body})

    def parse_func_stat(self) -> Node:
        start = self.pos
        self.eat("KEYWORD", "function")
        parts = [self.eat("NAME").value]
        while self.at("SYMBOL", "."):
            self.pos += 1
            parts.append(self.eat("NAME").value)
        method: Optional[str] = None
        if self.at("SYMBOL", ":"):
            self.pos += 1
            method = self.eat("NAME").value
        params, is_vararg, body = self.parse_funcbody()
        return Node("FuncDecl", start, self.pos, {
            "parts": parts,
            "method": method,
            "params": params,
            "vararg": is_vararg,
            "body": body,
        })

    def parse_local(self) -> Node:
        start = self.pos
        self.eat("KEYWORD", "local")
        if self.at("KEYWORD", "function"):
            self.pos += 1
            name = self.eat("NAME").value
            params, is_vararg, body = self.parse_funcbody()
            return Node("LocalFunc", start, self.pos, {
                "name": name,
                "params": params,
                "vararg": is_vararg,
                "body": body,
            })
        names = [self.eat("NAME").value]
        while self.at("SYMBOL", ","):
            self.pos += 1
            names.append(self.eat("NAME").value)
        values: List[Node] = []
        if self.at("SYMBOL", "="):
            self.pos += 1
            values = self.parse_explist()
        return Node("LocalAssign", start, self.pos, {"names": names, "values": values})

    def parse_funcbody(self) -> Tuple[List[str], bool, Node]:
        self.eat("SYMBOL", "(")
        params: List[str] = []
        is_vararg = False
        if not self.at("SYMBOL", ")"):
            if self.at("SYMBOL", "..."):
                self.pos += 1
                is_vararg = True
            else:
                params.append(self.eat("NAME").value)
                while self.at("SYMBOL", ","):
                    self.pos += 1
                    if self.at("SYMBOL", "..."):
                        self.pos += 1
                        is_vararg = True
                        break
                    params.append(self.eat("NAME").value)
        self.eat("SYMBOL", ")")
        body = self.parse_block()
        self.eat("KEYWORD", "end")
        return params, is_vararg, body

    def parse_explist(self) -> List[Node]:
        res = [self.parse_expr()]
        while self.at("SYMBOL", ","):
            self.pos += 1
            res.append(self.parse_expr())
        return res

    def parse_expr(self, min_prec: int = 0) -> Node:
        start = self.pos
        t = self.cur()
        if t.value in UNARY_OPS and (t.kind in ("SYMBOL", "KEYWORD")):
            op = t.value
            self.pos += 1
            operand = self.parse_expr(UNARY_PRECEDENCE)
            lhs = Node("UnOp", start, self.pos, {"op": op, "operand": operand})
        else:
            lhs = self.parse_simple_expr()

        while True:
            t = self.cur()
            if t.value in BINOP_PRECEDENCE and t.kind in ("SYMBOL", "KEYWORD"):
                l_prec, r_prec = BINOP_PRECEDENCE[t.value]
                if l_prec <= min_prec:
                    break
                op = t.value
                self.pos += 1
                rhs = self.parse_expr(r_prec)
                lhs = Node("BinOp", lhs.t_start, self.pos, {"op": op, "lhs": lhs, "rhs": rhs})
            else:
                break
        return lhs

    def parse_simple_expr(self) -> Node:
        t = self.cur()
        start = self.pos
        if t.kind == "NUMBER":
            self.pos += 1
            return Node("Number", start, self.pos, {"value": t.value})
        if t.kind == "STRING":
            self.pos += 1
            return Node("String", start, self.pos, {"value": t.value})
        if t.kind == "KEYWORD":
            if t.value == "nil":
                self.pos += 1
                return Node("Nil", start, self.pos)
            if t.value in ("true", "false"):
                self.pos += 1
                return Node("Bool", start, self.pos, {"value": t.value == "true"})
            if t.value == "function":
                self.pos += 1
                params, is_vararg, body = self.parse_funcbody()
                return Node("FuncExpr", start, self.pos, {"params": params, "vararg": is_vararg, "body": body})
        if self.at("SYMBOL", "..."):
            self.pos += 1
            return Node("Vararg", start, self.pos)
        if self.at("SYMBOL", "{"):
            return self.parse_table()
        return self.parse_suffixed_expr()

    def parse_primary_expr(self) -> Node:
        start = self.pos
        if self.at("SYMBOL", "("):
            self.pos += 1
            inner = self.parse_expr()
            self.eat("SYMBOL", ")")
            return Node("Paren", start, self.pos, {"expr": inner})
        if self.at("NAME"):
            tok = self.eat("NAME")
            return Node("Name", start, self.pos, {"name": tok.value})
        t = self.cur()
        raise LuaSyntaxError(f"{self.filename}:{t.line}: unexpected token {t.kind} {t.value!r}")

    def parse_suffixed_expr(self) -> Node:
        expr = self.parse_primary_expr()
        while True:
            if self.at("SYMBOL", "."):
                self.pos += 1
                field_name = self.eat("NAME").value
                expr = Node("Field", expr.t_start, self.pos, {"base": expr, "field": field_name})
            elif self.at("SYMBOL", "["):
                self.pos += 1
                key = self.parse_expr()
                self.eat("SYMBOL", "]")
                expr = Node("Index", expr.t_start, self.pos, {"base": expr, "key": key})
            elif self.at("SYMBOL", ":"):
                self.pos += 1
                mname = self.eat("NAME").value
                args = self.parse_funcargs()
                expr = Node("MethodCall", expr.t_start, self.pos, {"base": expr, "method": mname, "args": args})
            elif self.at("SYMBOL", "(") or self.at("STRING") or self.at("SYMBOL", "{"):
                args = self.parse_funcargs()
                expr = Node("Call", expr.t_start, self.pos, {"func": expr, "args": args})
            else:
                break
        return expr

    def parse_funcargs(self) -> List[Node]:
        if self.at("SYMBOL", "("):
            self.pos += 1
            args: List[Node] = []
            if not self.at("SYMBOL", ")"):
                args = self.parse_explist()
            self.eat("SYMBOL", ")")
            return args
        if self.at("SYMBOL", "{"):
            return [self.parse_table()]
        if self.at("STRING"):
            s = self.pos
            t = self.eat("STRING")
            return [Node("String", s, self.pos, {"value": t.value})]
        t = self.cur()
        raise LuaSyntaxError(f"{self.filename}:{t.line}: expected function arguments near {t.value!r}")

    def parse_table(self) -> Node:
        start = self.pos
        self.eat("SYMBOL", "{")
        fields: List[Tuple[Optional[Node], Node]] = []
        while not self.at("SYMBOL", "}"):
            if self.at("SYMBOL", "["):
                self.pos += 1
                k = self.parse_expr()
                self.eat("SYMBOL", "]")
                self.eat("SYMBOL", "=")
                v = self.parse_expr()
                fields.append((k, v))
            elif self.at("NAME") and self.peek(1).kind == "SYMBOL" and self.peek(1).value == "=":
                ks = self.pos
                kname = self.eat("NAME").value
                knode = Node("StringKey", ks, self.pos, {"name": kname})
                self.eat("SYMBOL", "=")
                v = self.parse_expr()
                fields.append((knode, v))
            else:
                v = self.parse_expr()
                fields.append((None, v))
            if self.at("SYMBOL", ",") or self.at("SYMBOL", ";"):
                self.pos += 1
            else:
                break
        self.eat("SYMBOL", "}")
        return Node("Table", start, self.pos, {"fields": fields})


def needs_space_between(prev_tok: Optional[Token], next_tok: Token) -> bool:
    if prev_tok is None or not prev_tok.value or not next_tok.value:
        return False
    prev_val = prev_tok.value
    next_val = next_tok.value
    c1 = prev_val[-1]
    c2 = next_val[0]
    w1 = c1.isalnum() or c1 == "_"
    w2 = c2.isalnum() or c2 == "_"
    if w1 and w2:
        return True
    if prev_tok.kind == "NUMBER" and (c2 == "." or w2):
        return True
    if c1 == "." and (c2 == "." or c2.isdigit()):
        return True
    if c1 == "-" and c2 == "-":
        return True
    if c1 in ("<", ">", "~", "=") and c2 == "=":
        return True
    if c1 == ":" and c2 == ":":
        return True
    if c1 == "[" and c2 in ("[", "="):
        return True
    return False


NO_BREAK_BEFORE = {"(", "[", "{", ".", ":", ",", ";", ")", "]", "}"}
NO_BREAK_AFTER = {".", ":"}


def collect_paren_stmt_starts(ast: Node) -> Set[int]:
    starts: Set[int] = set()
    for node in walk_nodes(ast):
        if node.kind == "Block":
            stmts = node.data["stmts"]
            for idx in range(1, len(stmts)):
                st = stmts[idx]
                if st.kind in ("CallStmt", "Assign"):
                    starts.add(st.t_start)
    return starts


def emit_tokens_compact(tokens: List[Token], ast: Optional[Node] = None, line_width: int = 120) -> str:
    paren_starts = collect_paren_stmt_starts(ast) if ast is not None else set()
    parts: List[str] = []
    cur_len = 0
    prev_tok: Optional[Token] = None
    for idx, tok in enumerate(tokens):
        if tok.kind in ("EOF", "COMMENT"):
            continue
        val = tok.value
        if idx in paren_starts and val == "(" and (prev_tok is None or prev_tok.value != ";"):
            parts.append(";")
            cur_len += 1
            prev_tok = Token("SYMBOL", ";", 0, 0, tok.line)
        sep = ""
        if prev_tok is not None and needs_space_between(prev_tok, tok):
            sep = " "
        can_break = (
            val not in NO_BREAK_BEFORE
            and (prev_tok is None or prev_tok.value not in NO_BREAK_AFTER)
        )
        if "\n" in val:
            parts.append(sep + val)
            cur_len = len(val.rsplit("\n", 1)[-1])
        elif can_break and cur_len + len(sep) + len(val) > line_width and cur_len > 0:
            parts.append("\n" + val)
            cur_len = len(val)
        else:
            parts.append(sep + val)
            cur_len += len(sep) + len(val)
        prev_tok = tok
    return "".join(parts) + "\n"


def emit_tokens_span(tokens: List[Token], start: int, end: int) -> str:
    parts: List[str] = []
    prev_tok: Optional[Token] = None
    for i in range(start, end):
        tok = tokens[i]
        if tok.kind in ("EOF", "COMMENT"):
            continue
        if prev_tok is not None and needs_space_between(prev_tok, tok):
            parts.append(" ")
        parts.append(tok.value)
        prev_tok = tok
    return "".join(parts)


def parse_text(src: str, name: str = "<chunk>") -> Tuple[List[Token], Node]:
    tokens = tokenize_lua(src, keep_comments=False)
    ast = LuaParser(tokens, name).parse_chunk()
    return tokens, ast


def parse_file(path: Path) -> Tuple[str, List[Token], Node]:
    src = path.read_text(encoding="utf-8", errors="surrogateescape")
    tokens, ast = parse_text(src, str(path))
    return src, tokens, ast


def unquote_lua_string(lit: str) -> Optional[str]:
    if len(lit) >= 2 and lit[0] in ("'", '"') and lit[-1] == lit[0]:
        body = lit[1:-1]
        return body.replace('\\"', '"').replace("\\'", "'").replace("\\\\", "\\")
    if lit.startswith("["):
        m = re.match(r"^\[(=*)\[(.*)\]\1\]$", lit, re.DOTALL)
        if m:
            body = m.group(2)
            if body.startswith("\n"):
                body = body[1:]
            return body
    return None


def walk_nodes(node: Any):
    if isinstance(node, Node):
        yield node
        for v in node.data.values():
            yield from walk_nodes(v)
    elif isinstance(node, list):
        for item in node:
            yield from walk_nodes(item)
    elif isinstance(node, tuple):
        for item in node:
            yield from walk_nodes(item)


def format_expr(node: Node, tokens: List[Token], indent: int = 0) -> str:
    k = node.kind
    if k == "Name":
        return node.data["name"]
    if k in ("Number", "String"):
        return node.data["value"]
    if k == "Nil":
        return "nil"
    if k == "Bool":
        return "true" if node.data["value"] else "false"
    if k == "Vararg":
        return "..."
    if k == "Paren":
        return "(" + format_expr(node.data["expr"], tokens, indent) + ")"
    if k == "UnOp":
        op = node.data["op"]
        sub = format_expr(node.data["operand"], tokens, indent)
        if op == "not" or (op == "-" and sub.startswith("-")):
            return f"{op} {sub}"
        return f"{op}{sub}"
    if k == "BinOp":
        op = node.data["op"]
        lhs = format_expr(node.data["lhs"], tokens, indent)
        rhs = format_expr(node.data["rhs"], tokens, indent)
        return f"{lhs} {op} {rhs}"
    if k == "Field":
        return f"{format_expr(node.data['base'], tokens, indent)}.{node.data['field']}"
    if k == "Index":
        return f"{format_expr(node.data['base'], tokens, indent)}[{format_expr(node.data['key'], tokens, indent)}]"
    if k == "Call":
        fn = format_expr(node.data["func"], tokens, indent)
        args = ", ".join(format_expr(a, tokens, indent) for a in node.data["args"])
        return f"{fn}({args})"
    if k == "MethodCall":
        base = format_expr(node.data["base"], tokens, indent)
        args = ", ".join(format_expr(a, tokens, indent) for a in node.data["args"])
        return f"{base}:{node.data['method']}({args})"
    if k == "FuncExpr":
        ps = list(node.data["params"])
        if node.data["vararg"]:
            ps.append("...")
        header = f"function({', '.join(ps)})"
        body_lines = format_block(node.data["body"], tokens, indent + 1)
        pad = "  " * indent
        if not body_lines:
            return f"{header} end"
        return header + "\n" + "\n".join(body_lines) + f"\n{pad}end"
    if k == "Table":
        fields = node.data["fields"]
        if not fields:
            return "{}"
        rendered = []
        for fk, fv in fields:
            v_str = format_expr(fv, tokens, indent)
            if fk is None:
                rendered.append(v_str)
            elif fk.kind == "StringKey":
                rendered.append(f"{fk.data['name']} = {v_str}")
            else:
                rendered.append(f"[{format_expr(fk, tokens, indent)}] = {v_str}")
        joined = ", ".join(rendered)
        if len(joined) <= 88 and "\n" not in joined:
            return "{ " + joined + " }"
        pad = "  " * indent
        ipad = "  " * (indent + 1)
        return "{\n" + ",\n".join(ipad + r for r in rendered) + f"\n{pad}}}"
    return emit_tokens_span(tokens, node.t_start, node.t_end)


def format_block(block: Node, tokens: List[Token], indent: int = 0) -> List[str]:
    lines: List[str] = []
    pad = "  " * indent
    prev_ended_expr = False
    for st in block.data["stmts"]:
        k = st.kind
        lead = ""
        if k in ("CallStmt", "Assign") and tokens[st.t_start].value == "(" and prev_ended_expr:
            lead = ";"
        if k == "LocalAssign":
            names = ", ".join(st.data["names"])
            vals = st.data["values"]
            if vals:
                v_str = ", ".join(format_expr(v, tokens, indent) for v in vals)
                lines.append(f"{pad}local {names} = {v_str}")
                prev_ended_expr = True
            else:
                lines.append(f"{pad}local {names}")
                prev_ended_expr = False
        elif k == "LocalFunc":
            ps = list(st.data["params"])
            if st.data["vararg"]:
                ps.append("...")
            lines.append(f"{pad}local function {st.data['name']}({', '.join(ps)})")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "FuncDecl":
            fname = ".".join(st.data["parts"])
            if st.data["method"]:
                fname += ":" + st.data["method"]
            ps = list(st.data["params"])
            if st.data["vararg"]:
                ps.append("...")
            lines.append(f"{pad}function {fname}({', '.join(ps)})")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "Assign":
            tgts = ", ".join(format_expr(t, tokens, indent) for t in st.data["targets"])
            vals = ", ".join(format_expr(v, tokens, indent) for v in st.data["values"])
            lines.append(f"{pad}{lead}{tgts} = {vals}")
            prev_ended_expr = True
        elif k == "CallStmt":
            lines.append(f"{pad}{lead}{format_expr(st.data['call'], tokens, indent)}")
            prev_ended_expr = True
        elif k == "If":
            for idx, (cond, bbody) in enumerate(st.data["branches"]):
                kw = "if" if idx == 0 else "elseif"
                lines.append(f"{pad}{kw} {format_expr(cond, tokens, indent)} then")
                lines.extend(format_block(bbody, tokens, indent + 1))
            if st.data["else_body"] is not None:
                lines.append(f"{pad}else")
                lines.extend(format_block(st.data["else_body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "While":
            lines.append(f"{pad}while {format_expr(st.data['cond'], tokens, indent)} do")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "Repeat":
            lines.append(f"{pad}repeat")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}until {format_expr(st.data['cond'], tokens, indent)}")
            prev_ended_expr = True
        elif k == "Do":
            lines.append(f"{pad}do")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "NumericFor":
            bounds = [format_expr(st.data["start"], tokens, indent), format_expr(st.data["stop"], tokens, indent)]
            if st.data["step"] is not None:
                bounds.append(format_expr(st.data["step"], tokens, indent))
            lines.append(f"{pad}for {st.data['var']} = {', '.join(bounds)} do")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "GenericFor":
            vs = ", ".join(st.data["vars"])
            its = ", ".join(format_expr(it, tokens, indent) for it in st.data["iters"])
            lines.append(f"{pad}for {vs} in {its} do")
            lines.extend(format_block(st.data["body"], tokens, indent + 1))
            lines.append(f"{pad}end")
            prev_ended_expr = False
        elif k == "Return":
            if st.data["exprs"]:
                es = ", ".join(format_expr(e, tokens, indent) for e in st.data["exprs"])
                lines.append(f"{pad}return {es}")
            else:
                lines.append(f"{pad}return")
            prev_ended_expr = False
        elif k == "Break":
            lines.append(f"{pad}break")
            prev_ended_expr = False
        elif k == "Goto":
            lines.append(f"{pad}goto {st.data['label']}")
            prev_ended_expr = False
        elif k == "Label":
            lines.append(f"{pad}::{st.data['label']}::")
            prev_ended_expr = False
    return lines


def has_patched_token(tokens: List[Token], start: int, end: int) -> bool:
    for i in range(start, end):
        if "_patched" in tokens[i].value:
            return True
    return False


def is_patch_flag_assign(st: Node, tokens: List[Token]) -> bool:
    if st.kind != "Assign":
        return False
    if len(st.data["targets"]) != 1:
        return False
    return has_patched_token(tokens, st.data["targets"][0].t_start, st.data["targets"][0].t_end)


def is_rawset_patch_stmt(st: Node, tokens: List[Token]) -> bool:
    if st.kind != "CallStmt":
        return False
    c = st.data["call"]
    if c.kind == "Call" and c.data["func"].kind == "Name" and c.data["func"].data["name"] == "rawset":
        args = c.data["args"]
        if len(args) >= 2 and args[1].kind == "String" and "_patched" in args[1].data["value"]:
            return True
    return False


def names_used_in_span(tokens: List[Token], start: int, end: int) -> Set[str]:
    return {tokens[i].value for i in range(start, end) if tokens[i].kind == "NAME"}


def extract_cross_target_and_tag(cond: Node, tokens: List[Token]) -> Optional[Tuple[str, str]]:
    for sub in walk_nodes(cond):
        if sub.kind == "Field" and "_patched" in sub.data["field"]:
            base_code = emit_tokens_span(tokens, sub.data["base"].t_start, sub.data["base"].t_end)
            clean_tag = sub.data["field"].replace("_patched", "hook_")
            return base_code, clean_tag
        if sub.kind == "Call" and sub.data["func"].kind == "Name" and sub.data["func"].data["name"] == "rawget":
            args = sub.data["args"]
            if len(args) >= 2 and args[1].kind == "String" and "_patched" in args[1].data["value"]:
                base_code = emit_tokens_span(tokens, args[0].t_start, args[0].t_end)
                raw_s = unquote_lua_string(args[1].data["value"]) or "hook"
                clean_tag = raw_s.replace("_patched", "hook_")
                return base_code, clean_tag
    return None


def flatten_module_block(block: Node, tokens: List[Token], stats: Dict[str, int]) -> str:
    stmts = block.data["stmts"]

    dead_stmt_indices: Set[int] = set()
    b_call_strip_names: Dict[int, Set[str]] = {}
    replacements: Dict[int, str] = {}

    for idx, st in enumerate(stmts):
        if is_patch_flag_assign(st, tokens) or is_rawset_patch_stmt(st, tokens):
            dead_stmt_indices.add(idx)
            stats["patch_flags_removed"] += 1
            continue

        if st.kind == "If" and len(st.data["branches"]) == 1 and st.data["else_body"] is None:
            cond, body = st.data["branches"][0]
            if has_patched_token(tokens, cond.t_start, cond.t_end):
                cross = extract_cross_target_and_tag(cond, tokens)
                if cross is None:
                    inner_stmts = [
                        s for s in body.data["stmts"]
                        if not is_patch_flag_assign(s, tokens) and not is_rawset_patch_stmt(s, tokens)
                    ]
                    pure_overwrites: Set[str] = set()
                    seen_names_before: Set[str] = set()
                    has_locals = False
                    for ist in inner_stmts:
                        if ist.kind in ("LocalAssign", "LocalFunc"):
                            has_locals = True
                        if (
                            ist.kind == "FuncDecl"
                            and len(ist.data["parts"]) == 1
                            and ist.data["method"] is None
                        ):
                            fn_name = ist.data["parts"][0]
                            if fn_name not in seen_names_before:
                                pure_overwrites.add(fn_name)
                        seen_names_before |= names_used_in_span(tokens, ist.t_start, ist.t_end)

                    for fn_name in sorted(pure_overwrites):
                        def_idx: Optional[int] = None
                        b_idx: Optional[int] = None
                        for pidx in range(idx):
                            if pidx in dead_stmt_indices:
                                continue
                            pst = stmts[pidx]
                            if (
                                pst.kind == "FuncDecl"
                                and len(pst.data["parts"]) == 1
                                and pst.data["method"] is None
                                and pst.data["parts"][0] == fn_name
                            ):
                                def_idx = pidx
                                b_idx = None
                            elif pst.kind == "CallStmt" and pst.data["call"].kind == "Call":
                                c = pst.data["call"]
                                if c.data["func"].kind == "Name" and c.data["func"].data["name"] in ("_B", "_BT"):
                                    cargs = c.data["args"]
                                    for ai in range(1, len(cargs) - 1, 2):
                                        if cargs[ai].kind == "String" and unquote_lua_string(cargs[ai].data["value"]) == fn_name:
                                            b_idx = pidx
                                            def_idx = None
                        cand_idx = def_idx if def_idx is not None else b_idx
                        if cand_idx is not None:
                            used_between = False
                            for midx in range(cand_idx + 1, idx):
                                if midx in dead_stmt_indices:
                                    continue
                                if fn_name in names_used_in_span(tokens, stmts[midx].t_start, stmts[midx].t_end):
                                    used_between = True
                                    break
                            if not used_between:
                                if def_idx is not None:
                                    dead_stmt_indices.add(def_idx)
                                    stats["shadowed_funcs_deleted"] += 1
                                elif b_idx is not None:
                                    b_call_strip_names.setdefault(b_idx, set()).add(fn_name)
                                    stats["shadowed_b_bindings_deleted"] += 1

                    rendered_inner = " ".join(
                        flatten_any_stmt(ist, tokens, stats) for ist in inner_stmts
                    )
                    if not rendered_inner.strip():
                        dead_stmt_indices.add(idx)
                    elif has_locals:
                        replacements[idx] = f"do {rendered_inner} end"
                    else:
                        replacements[idx] = rendered_inner
                    stats["module_patches_flattened"] += 1
                    continue

    out_chunks: List[str] = []
    for idx, st in enumerate(stmts):
        if idx in dead_stmt_indices:
            continue
        if idx in replacements:
            chunk = replacements[idx]
        elif idx in b_call_strip_names:
            chunk = rewrite_b_call_stripping(st, tokens, b_call_strip_names[idx])
            if not chunk:
                continue
        else:
            chunk = flatten_any_stmt(st, tokens, stats)
        if chunk:
            if chunk.lstrip().startswith("(") and out_chunks:
                out_chunks.append(";" + chunk)
            else:
                out_chunks.append(chunk)
    return " ".join(out_chunks)


def rewrite_b_call_stripping(st: Node, tokens: List[Token], strip_names: Set[str]) -> str:
    c = st.data["call"]
    fn_code = emit_tokens_span(tokens, c.data["func"].t_start, c.data["func"].t_end)
    args = c.data["args"]
    kept_args = [emit_tokens_span(tokens, args[0].t_start, args[0].t_end)]
    for ai in range(1, len(args), 2):
        k_arg = args[ai]
        v_arg = args[ai + 1]
        k_name = unquote_lua_string(k_arg.data["value"]) if k_arg.kind == "String" else None
        if k_name in strip_names:
            continue
        kept_args.append(emit_tokens_span(tokens, k_arg.t_start, k_arg.t_end))
        kept_args.append(emit_tokens_span(tokens, v_arg.t_start, v_arg.t_end))
    if len(kept_args) <= 1:
        return ""
    return f"{fn_code}({','.join(kept_args)})"


def flatten_any_stmt(st: Node, tokens: List[Token], stats: Dict[str, int]) -> str:
    if not has_patched_token(tokens, st.t_start, st.t_end):
        if st.kind == "CallStmt":
            c = st.data["call"]
            if c.kind == "Call" and c.data["func"].kind == "Name" and c.data["func"].data["name"] == "_R":
                return emit_tokens_span(tokens, st.t_start, st.t_end)
        return emit_tokens_span(tokens, st.t_start, st.t_end)

    if is_patch_flag_assign(st, tokens) or is_rawset_patch_stmt(st, tokens):
        stats["patch_flags_removed"] += 1
        return ""

    if st.kind == "CallStmt":
        c = st.data["call"]
        if c.kind == "Call" and c.data["func"].kind == "Name" and c.data["func"].data["name"] == "_R":
            args = c.data["args"]
            if len(args) >= 2 and args[1].kind == "FuncExpr":
                m_str = emit_tokens_span(tokens, args[0].t_start, args[0].t_end)
                fn_node = args[1]
                fb = fn_node.data["body"]
                if (
                    len(args) >= 3
                    and len(fb.data["stmts"]) == 1
                    and fb.data["stmts"][0].kind == "Return"
                    and len(fb.data["stmts"][0].data["exprs"]) == 1
                    and fb.data["stmts"][0].data["exprs"][0].kind == "FuncExpr"
                ):
                    inner_fn = fb.data["stmts"][0].data["exprs"][0]
                    ps = list(inner_fn.data["params"])
                    if inner_fn.data["vararg"]:
                        ps.append("...")
                    body_code = flatten_module_block(inner_fn.data["body"], tokens, stats)
                    arg3 = emit_tokens_span(tokens, args[2].t_start, args[2].t_end)
                    return f"_R({m_str},function()return function({','.join(ps)}){body_code} end end,{arg3})"
                ps = list(fn_node.data["params"])
                if fn_node.data["vararg"]:
                    ps.append("...")
                body_code = flatten_module_block(fb, tokens, stats)
                extra = ""
                if len(args) >= 3:
                    extra = "," + ",".join(emit_tokens_span(tokens, a.t_start, a.t_end) for a in args[2:])
                return f"_R({m_str},function({','.join(ps)}){body_code} end{extra})"

    if st.kind == "If" and len(st.data["branches"]) == 1 and st.data["else_body"] is None:
        cond, body = st.data["branches"][0]
        if has_patched_token(tokens, cond.t_start, cond.t_end):
            if "rewardData._patchedAudit3RewardData" in emit_tokens_span(tokens, cond.t_start, cond.t_end).replace(" ", ""):
                stats["cross_patches_converted"] += 1
                return ""
            cross = extract_cross_target_and_tag(cond, tokens)
            if cross is not None:
                base_code, clean_tag = cross
                inner_stmts = [
                    s for s in body.data["stmts"]
                    if not is_patch_flag_assign(s, tokens) and not is_rawset_patch_stmt(s, tokens)
                ]
                inner_code = " ".join(flatten_any_stmt(ist, tokens, stats) for ist in inner_stmts)
                stats["cross_patches_converted"] += 1
                return f'require("packs.init").once({base_code},"{clean_tag}",function() {inner_code} end)'

    k = st.kind
    if k == "Do":
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"do {inner} end"
    if k == "GenericFor":
        vs = ",".join(st.data["vars"])
        its = ",".join(emit_tokens_span(tokens, it.t_start, it.t_end) for it in st.data["iters"])
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"for {vs} in {its} do {inner} end"
    if k == "NumericFor":
        bounds = [emit_tokens_span(tokens, st.data["start"].t_start, st.data["start"].t_end), emit_tokens_span(tokens, st.data["stop"].t_start, st.data["stop"].t_end)]
        if st.data["step"] is not None:
            bounds.append(emit_tokens_span(tokens, st.data["step"].t_start, st.data["step"].t_end))
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"for {st.data['var']}={','.join(bounds)} do {inner} end"
    if k == "While":
        c_code = emit_tokens_span(tokens, st.data["cond"].t_start, st.data["cond"].t_end)
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"while {c_code} do {inner} end"
    if k == "Repeat":
        c_code = emit_tokens_span(tokens, st.data["cond"].t_start, st.data["cond"].t_end)
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"repeat {inner} until {c_code}"
    if k == "LocalFunc":
        ps = list(st.data["params"])
        if st.data["vararg"]:
            ps.append("...")
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"local function {st.data['name']}({','.join(ps)}) {inner} end"
    if k == "FuncDecl":
        fname = ".".join(st.data["parts"])
        if st.data["method"]:
            fname += ":" + st.data["method"]
        ps = list(st.data["params"])
        if st.data["vararg"]:
            ps.append("...")
        inner = flatten_module_block(st.data["body"], tokens, stats)
        return f"function {fname}({','.join(ps)}) {inner} end"
    if k == "If":
        parts = []
        for bidx, (cnd, bdy) in enumerate(st.data["branches"]):
            kw = "if" if bidx == 0 else "elseif"
            c_code = emit_tokens_span(tokens, cnd.t_start, cnd.t_end)
            b_code = flatten_module_block(bdy, tokens, stats)
            parts.append(f"{kw} {c_code} then {b_code}")
        if st.data["else_body"] is not None:
            e_code = flatten_module_block(st.data["else_body"], tokens, stats)
            parts.append(f"else {e_code}")
        parts.append("end")
        return " ".join(parts)

    if st.kind == "CallStmt" and st.data["call"].kind == "Call":
        c = st.data["call"]
        fn_code = emit_tokens_span(tokens, c.data["func"].t_start, c.data["func"].t_end)
        new_args = []
        for a in c.data["args"]:
            if a.kind == "FuncExpr" and has_patched_token(tokens, a.t_start, a.t_end):
                ps = list(a.data["params"])
                if a.data["vararg"]:
                    ps.append("...")
                b_code = flatten_module_block(a.data["body"], tokens, stats)
                new_args.append(f"function({','.join(ps)}) {b_code} end")
            else:
                new_args.append(emit_tokens_span(tokens, a.t_start, a.t_end))
        return f"{fn_code}({','.join(new_args)})"

    return emit_tokens_span(tokens, st.t_start, st.t_end)


def cmd_flatten_patches(lua_root: Path) -> int:
    stats = {
        "files_modified": 0,
        "module_patches_flattened": 0,
        "shadowed_funcs_deleted": 0,
        "shadowed_b_bindings_deleted": 0,
        "cross_patches_converted": 0,
        "patch_flags_removed": 0,
    }
    for f in sorted(lua_root.rglob("*.lua")):
        src = f.read_text(encoding="utf-8", errors="surrogateescape")
        if "_patched" not in src:
            continue
        tokens, ast = parse_text(src, str(f))
        new_raw = flatten_module_block(ast, tokens, stats)
        new_toks, new_ast = parse_text(new_raw, str(f))
        is_pack = "packs" in f.relative_to(lua_root).parts and f.name != "init.lua"
        if is_pack:
            formatted = emit_tokens_compact(new_toks, ast=new_ast, line_width=120)
        else:
            formatted = "\n".join(format_block(new_ast, new_toks, 0)) + "\n"
        check_toks, _ = parse_text(formatted, str(f))
        if any("_patched" in t.value for t in check_toks):
            rem = [t.value for t in check_toks if "_patched" in t.value]
            raise RuntimeError(f"Residual _patched tokens in {f}: {rem}")
        f.write_text(formatted, encoding="utf-8", errors="surrogateescape")
        stats["files_modified"] += 1

    print(json.dumps(stats, indent=2))
    return 0


def load_pak_lua_info(pak_path: Optional[Path], override_rels: Set[str]) -> Tuple[Set[str], Set[str]]:
    pak_mods: Set[str] = set()
    pak_words: Set[str] = set()
    if pak_path is None or not pak_path.exists():
        return pak_mods, pak_words
    zstd = ctypes.CDLL("/usr/lib/x86_64-linux-gnu/libzstd.so.1")
    zstd.ZSTD_createDCtx.restype = ctypes.c_void_p
    zstd.ZSTD_createDDict.argtypes = [ctypes.c_char_p, ctypes.c_size_t]
    zstd.ZSTD_createDDict.restype = ctypes.c_void_p
    zstd.ZSTD_decompressDCtx.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_size_t]
    zstd.ZSTD_decompressDCtx.restype = ctypes.c_size_t
    zstd.ZSTD_decompress_usingDDict.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_void_p]
    zstd.ZSTD_decompress_usingDDict.restype = ctypes.c_size_t

    word_re = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
    with pak_path.open("rb") as fp:
        mm = mmap.mmap(fp.fileno(), 0, access=mmap.ACCESS_READ)
        _, _, _, bcnt, _, boff, poff, doff, dlen, _, blob_off, _, _ = struct.unpack("<8sIIIIQQQIIQQ8s", mm[:80])
        ddict = zstd.ZSTD_createDDict(mm[doff:doff + dlen], dlen) if dlen > 0 else None
        dctx = zstd.ZSTD_createDCtx()
        for i in range(bcnt):
            off = boff + i * 40
            h, p_off, p_len, b_off, c_len, o_len, codec, _ = struct.unpack("<QIIQIIBB6x", mm[off:off + 40])
            if h == 0:
                continue
            p = mm[poff + p_off:poff + p_off + p_len].decode("utf-8", errors="replace")
            lp = p.lower()
            if lp.endswith(".lua"):
                clean = lp[:-4]
                if clean.startswith("scripts/"):
                    clean = clean[len("scripts/"):]
                pak_mods.add(clean)
                if clean not in override_rels:
                    comp = mm[blob_off + b_off:blob_off + b_off + c_len]
                    if codec == 0:
                        raw = comp
                    elif codec == 1:
                        buf = ctypes.create_string_buffer(o_len)
                        rc = zstd.ZSTD_decompressDCtx(dctx, buf, o_len, comp, c_len)
                        raw = buf.raw[:rc]
                    else:
                        buf = ctypes.create_string_buffer(o_len)
                        rc = zstd.ZSTD_decompress_usingDDict(dctx, buf, o_len, comp, c_len, ddict)
                        raw = buf.raw[:rc]
                    if not raw.startswith(b"\xfe\xfe\xfe\xfe"):
                        pak_words.update(word_re.findall(raw.decode("utf-8", errors="ignore")))
    return pak_mods, pak_words


def cmd_prune_dead(lua_root: Path, pak_path: Optional[Path]) -> int:
    referenced_s: Set[int] = set()
    local_mods: Set[str] = set()
    files_by_word: Dict[str, Set[str]] = {}
    word_re = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")

    for f in sorted(lua_root.rglob("*.lua")):
        rel = str(f.relative_to(lua_root)).replace("\\", "/")
        if not rel.startswith("packs/"):
            local_mods.add(rel[:-4].lower())
        src, toks, ast = parse_file(f)
        for w in set(word_re.findall(src)):
            files_by_word.setdefault(w, set()).add(rel)
        if f.name == "init.lua":
            for t in toks:
                if t.kind == "NUMBER" and t.value.isdigit():
                    referenced_s.add(int(t.value))
        for node in walk_nodes(ast):
            if node.kind == "Call":
                fn = node.data["func"]
                args = node.data["args"]
                if fn.kind == "Name" and fn.data["name"] in ("_R", "_A") and len(args) >= 2:
                    if args[0].kind == "String":
                        m = unquote_lua_string(args[0].data["value"])
                        if m:
                            local_mods.add(m.replace(".", "/").lower())
                fn_str = emit_tokens_span(toks, fn.t_start, fn.t_end)
                if fn_str in ("_B", "_BT", "P.b", "P.bt"):
                    for a in args[1:]:
                        if a.kind == "Number" and a.data["value"].isdigit():
                            referenced_s.add(int(a.data["value"]))

    removed_s_total = 0
    for shard in sorted((lua_root / "packs").glob("shared_methods_*.lua")):
        _, toks, ast = parse_file(shard)
        kept_stmts: List[str] = []
        removed_here = 0
        for st in ast.data["stmts"]:
            drop = False
            if st.kind == "Assign" and len(st.data["targets"]) == 1:
                tgt = st.data["targets"][0]
                if tgt.kind == "Index" and tgt.data["base"].kind == "Name" and tgt.data["base"].data["name"] == "S":
                    k = tgt.data["key"]
                    if k.kind == "Number" and k.data["value"].isdigit():
                        sid = int(k.data["value"])
                        if sid not in referenced_s:
                            drop = True
                            removed_here += 1
            if not drop:
                kept_stmts.append(emit_tokens_span(toks, st.t_start, st.t_end))
        if removed_here > 0:
            new_raw = " ".join(kept_stmts)
            ntoks, nast = parse_text(new_raw, str(shard))
            shard.write_text(emit_tokens_compact(ntoks, ast=nast), encoding="utf-8", errors="surrogateescape")
            removed_s_total += removed_here

    pak_mods, pak_words = load_pak_lua_info(pak_path, local_mods)
    all_mods = local_mods | pak_mods

    c1_path = lua_root / "packs/pack_consts_01.lua"
    c2_path = lua_root / "packs/pack_consts_02.lua"
    m1_path = lua_root / "packs/pack_manager_01.lua"

    _, c1_toks, c1_ast = parse_file(c1_path)
    panel_entries: Dict[str, str] = {}
    for node in walk_nodes(c1_ast):
        if node.kind == "Call" and node.data["func"].kind == "Name" and node.data["func"].data["name"] == "_R":
            args = node.data["args"]
            if args and args[0].kind == "String" and unquote_lua_string(args[0].data["value"]) == "game/consts/PanelNameConst":
                for st in args[1].data["body"].data["stmts"]:
                    if st.kind == "Assign":
                        for tgt, val in zip(st.data["targets"], st.data["values"]):
                            if tgt.kind == "Name" and val.kind == "String":
                                panel_entries[tgt.data["name"]] = unquote_lua_string(val.data["value"]) or ""

    allowed_reg_files = {"packs/pack_consts_01.lua", "packs/pack_consts_02.lua", "packs/pack_manager_01.lua"}
    prunable_panels: Set[str] = set()
    for k, mod_dot in panel_entries.items():
        if mod_dot.replace(".", "/").lower() not in all_mods:
            refs = files_by_word.get(k, set())
            if refs <= allowed_reg_files and k not in pak_words:
                prunable_panels.add(k)

    if prunable_panels:
        new_c1_stmts = []
        for st in c1_ast.data["stmts"]:
            if st.kind == "CallStmt" and st.data["call"].kind == "Call":
                c = st.data["call"]
                args = c.data["args"]
                if (
                    c.data["func"].kind == "Name"
                    and c.data["func"].data["name"] == "_R"
                    and args
                    and args[0].kind == "String"
                    and unquote_lua_string(args[0].data["value"]) == "game/consts/PanelNameConst"
                ):
                    inner_kept = []
                    for ist in args[1].data["body"].data["stmts"]:
                        if (
                            ist.kind == "Assign"
                            and len(ist.data["targets"]) == 1
                            and ist.data["targets"][0].kind == "Name"
                            and ist.data["targets"][0].data["name"] in prunable_panels
                        ):
                            continue
                        inner_kept.append(emit_tokens_span(c1_toks, ist.t_start, ist.t_end))
                    new_c1_stmts.append(f'_R("game/consts/PanelNameConst",function(...) {" ".join(inner_kept)} end)')
                    continue
            new_c1_stmts.append(emit_tokens_span(c1_toks, st.t_start, st.t_end))
        nt, na = parse_text(" ".join(new_c1_stmts), str(c1_path))
        c1_path.write_text(emit_tokens_compact(nt, ast=na), encoding="utf-8", errors="surrogateescape")

        c2_txt = c2_path.read_text(encoding="utf-8", errors="surrogateescape")
        for pk in prunable_panels:
            c2_txt = re.sub(rf"\b{re.escape(pk)}\s*=\s*true\s*,?", "", c2_txt)
        nt2, na2 = parse_text(c2_txt, str(c2_path))
        c2_path.write_text(emit_tokens_compact(nt2, ast=na2), encoding="utf-8", errors="surrogateescape")

        _, m1_toks, m1_ast = parse_file(m1_path)

        def strip_panel_mgr_block(blk: Node) -> str:
            kept = []
            for st in blk.data["stmts"]:
                st_code = emit_tokens_span(m1_toks, st.t_start, st.t_end)
                if st.kind == "Assign" and any(f"panelNameConst.{pk}" in st_code.replace(" ", "") for pk in prunable_panels):
                    continue
                if st.kind == "CallStmt" and st.data["call"].kind == "Call":
                    c = st.data["call"]
                    args = c.data["args"]
                    if c.data["func"].kind == "Name" and c.data["func"].data["name"] == "_R" and len(args) >= 2 and args[1].kind == "FuncExpr":
                        fb = args[1].data["body"]
                        if (
                            len(args) >= 3
                            and len(fb.data["stmts"]) == 1
                            and fb.data["stmts"][0].kind == "Return"
                            and fb.data["stmts"][0].data["exprs"][0].kind == "FuncExpr"
                        ):
                            ifn = fb.data["stmts"][0].data["exprs"][0]
                            ps = list(ifn.data["params"]) + (["..."] if ifn.data["vararg"] else [])
                            bcode = strip_panel_mgr_block(ifn.data["body"])
                            mstr = emit_tokens_span(m1_toks, args[0].t_start, args[0].t_end)
                            a3 = emit_tokens_span(m1_toks, args[2].t_start, args[2].t_end)
                            kept.append(f"_R({mstr},function()return function({','.join(ps)}) {bcode} end end,{a3})")
                            continue
                if st.kind == "FuncDecl":
                    fname = ".".join(st.data["parts"]) + ((":" + st.data["method"]) if st.data["method"] else "")
                    ps = list(st.data["params"]) + (["..."] if st.data["vararg"] else [])
                    bcode = strip_panel_mgr_block(st.data["body"])
                    kept.append(f"function {fname}({','.join(ps)}) {bcode} end")
                    continue
                kept.append(st_code)
            return " ".join(kept)

        m1_new = strip_panel_mgr_block(m1_ast)
        ntm, nam = parse_text(m1_new, str(m1_path))
        m1_path.write_text(emit_tokens_compact(ntm, ast=nam), encoding="utf-8", errors="surrogateescape")

    print(json.dumps({
        "dead_shared_methods_deleted": removed_s_total,
        "ghost_panel_consts_pruned": len(prunable_panels),
    }, indent=2))
    return 0


def cmd_unpack(packs_dir: Path, out_dir: Path) -> int:
    out_dir.mkdir(parents=True, exist_ok=True)
    mods_dir = out_dir / "modules"
    shards_dir = out_dir / "shards"
    mods_dir.mkdir(parents=True, exist_ok=True)
    shards_dir.mkdir(parents=True, exist_ok=True)
    manifest: Dict[str, Any] = {"packs": {}}

    for pf in sorted(packs_dir.glob("*.lua")):
        if pf.name == "init.lua":
            continue
        _, toks, ast = parse_file(pf)
        if pf.name.startswith("shared_methods_"):
            formatted = "\n".join(format_block(ast, toks, 0)) + "\n"
            (shards_dir / pf.name).write_text(formatted, encoding="utf-8", errors="surrogateescape")
            manifest["packs"][pf.name] = {"kind": "shard", "file": f"shards/{pf.name}"}
            continue
        entries = []
        preamble = []
        for idx, st in enumerate(ast.data["stmts"]):
            if st.kind == "CallStmt" and st.data["call"].kind == "Call":
                c = st.data["call"]
                args = c.data["args"]
                if c.data["func"].kind == "Name" and c.data["func"].data["name"] == "_R" and len(args) >= 2 and args[0].kind == "String":
                    mod_key = unquote_lua_string(args[0].data["value"]) or f"mod_{idx}"
                    fn_node = args[1]
                    is_factory = len(args) >= 3 and emit_tokens_span(toks, args[2].t_start, args[2].t_end) == "true"
                    if is_factory and fn_node.kind == "FuncExpr":
                        inner_fn = fn_node.data["body"].data["stmts"][0].data["exprs"][0]
                        mod_lines = format_block(inner_fn.data["body"], toks, 0)
                        params = list(inner_fn.data["params"]) + (["..."] if inner_fn.data["vararg"] else [])
                    else:
                        mod_lines = format_block(fn_node.data["body"], toks, 0)
                        params = list(fn_node.data["params"]) + (["..."] if fn_node.data["vararg"] else [])
                    rel_mod_path = f"{mod_key}.lua"
                    target = mods_dir / rel_mod_path
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_text("\n".join(mod_lines) + "\n", encoding="utf-8", errors="surrogateescape")
                    entries.append({
                        "kind": "_R",
                        "mod_key": mod_key,
                        "params": params,
                        "is_factory": is_factory,
                        "file": f"modules/{rel_mod_path}",
                    })
                    continue
            stmt_code = "\n".join(format_block(Node("Block", st.t_start, st.t_end, {"stmts": [st]}), toks, 0))
            if not entries:
                preamble.append(stmt_code)
            else:
                entries.append({"kind": "raw", "code": stmt_code})
        manifest["packs"][pf.name] = {"kind": "pack", "preamble": preamble, "entries": entries}

    (out_dir / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Unpacked {len(manifest['packs'])} pack files into {out_dir}")
    return 0


def cmd_pack(in_dir: Path, packs_dir: Path) -> int:
    manifest = json.loads((in_dir / "manifest.json").read_text(encoding="utf-8"))
    packs_dir.mkdir(parents=True, exist_ok=True)
    count = 0
    for pname, info in manifest["packs"].items():
        target = packs_dir / pname
        if info["kind"] == "shard":
            src_path = in_dir / info["file"]
            _, toks, ast = parse_file(src_path)
            target.write_text(emit_tokens_compact(toks, ast=ast), encoding="utf-8", errors="surrogateescape")
            count += 1
            continue
        chunks: List[str] = list(info["preamble"])
        for ent in info["entries"]:
            if ent["kind"] == "raw":
                chunks.append(ent["code"])
            else:
                mpath = in_dir / ent["file"]
                _, mtoks, mast = parse_file(mpath)
                mbody = emit_tokens_span(mtoks, 0, len(mtoks) - 1)
                pstr = ",".join(ent["params"])
                mkey_lit = json.dumps(ent["mod_key"])
                if ent["is_factory"]:
                    chunks.append(f"_R({mkey_lit},function()return function({pstr}) {mbody} end end,true)")
                else:
                    chunks.append(f"_R({mkey_lit},function({pstr}) {mbody} end)")
        joined = "\n".join(chunks)
        ptoks, past = parse_text(joined, str(target))
        target.write_text(emit_tokens_compact(ptoks, ast=past), encoding="utf-8", errors="surrogateescape")
        count += 1
    print(f"Packed {count} pack files into {packs_dir}")
    return 0


def cmd_parse_all(lua_root: Path) -> int:
    files = sorted(lua_root.rglob("*.lua"))
    ok = 0
    for f in files:
        parse_file(f)
        ok += 1
    print(f"OK parsed {ok}/{len(files)} Lua files into full AST")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_parse = sub.add_parser("parse-all")
    p_parse.add_argument("--lua-root", type=Path, required=True)

    p_flat = sub.add_parser("flatten-patches")
    p_flat.add_argument("--lua-root", type=Path, required=True)

    p_prune = sub.add_parser("prune-dead")
    p_prune.add_argument("--lua-root", type=Path, required=True)
    p_prune.add_argument("--pak", type=Path, default=None)

    p_unpack = sub.add_parser("unpack")
    p_unpack.add_argument("--packs-dir", type=Path, required=True)
    p_unpack.add_argument("--out-dir", type=Path, required=True)

    p_pack = sub.add_parser("pack")
    p_pack.add_argument("--in-dir", type=Path, required=True)
    p_pack.add_argument("--packs-dir", type=Path, required=True)

    args = ap.parse_args()
    if args.cmd == "parse-all":
        return cmd_parse_all(args.lua_root)
    if args.cmd == "flatten-patches":
        return cmd_flatten_patches(args.lua_root)
    if args.cmd == "prune-dead":
        return cmd_prune_dead(args.lua_root, args.pak)
    if args.cmd == "unpack":
        return cmd_unpack(args.packs_dir, args.out_dir)
    if args.cmd == "pack":
        return cmd_pack(args.in_dir, args.packs_dir)
    return 1


if __name__ == "__main__":
    sys.exit(main())
