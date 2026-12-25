"""Audit vendored assembly objects for symbol, section, and instruction hygiene."""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from dataclasses import dataclass
from pathlib import Path
from typing import Any, cast

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "tools" / "asm_sources.toml"
ASM_DIR = ROOT / "src" / "asm"
PREFIX = "baskingspot_"

FORBIDDEN_X86 = {
    "clflush",
    "clflushopt",
    "clts",
    "cli",
    "cpuid",
    "encls",
    "enclu",
    "enclv",
    "hlt",
    "in",
    "insb",
    "insd",
    "insl",
    "insw",
    "invpcid",
    "int",
    "int3",
    "into",
    "invd",
    "invlpg",
    "iret",
    "iretq",
    "lgdt",
    "lidt",
    "lldt",
    "lmsw",
    "ltr",
    "rdpid",
    "rdrand",
    "rdseed",
    "smsw",
    "monitor",
    "mwait",
    "out",
    "outsb",
    "outsd",
    "outsl",
    "outsw",
    "rdmsr",
    "rdpmc",
    "rdtsc",
    "rdtscp",
    "sti",
    "swapgs",
    "syscall",
    "sysenter",
    "sysexit",
    "sysret",
    "vmcall",
    "vmlaunch",
    "vmread",
    "vmresume",
    "vmxoff",
    "vmxon",
    "wbinvd",
    "wrpkru",
    "wrmsr",
    "xgetbv",
    "xsetbv",
}

FORBIDDEN_ARM = {
    "at",
    "brk",
    "dc",
    "dcps1",
    "dcps2",
    "dcps3",
    "dmb",
    "drps",
    "dsb",
    "eret",
    "hlt",
    "hvc",
    "ic",
    "isb",
    "mrs",
    "msr",
    "sev",
    "sevl",
    "smc",
    "smstart",
    "smstop",
    "svc",
    "sys",
    "sysl",
    "tlbi",
    "wfe",
    "wfet",
    "wfi",
    "wfit",
}

ALLOWED_SYSTEM_REGISTERS = {"dit", "fpsr", "s3_3_c4_c2_5"}

PREFIXES = {"addr32", "data16", "lock", "rep", "repne", "repnz", "repz"}


@dataclass
class UpstreamGroup:
    name: str
    project: str
    version: str
    reference: str
    files: list[str]
    allowed_instructions: frozenset[str] = frozenset()


def tool(name: str) -> str:
    path = shutil.which(name)
    if path is None:
        raise SystemExit(f"check-asm: missing required tool: {name}")
    return path


def load_manifest() -> tuple[list[str], list[UpstreamGroup]]:
    data: dict[str, Any] = tomllib.loads(MANIFEST.read_text())
    in_tree_raw = cast(dict[str, Any], data.get("in_tree", {}))
    in_tree = [str(item) for item in cast(list[object], in_tree_raw.get("files", []))]
    groups: list[UpstreamGroup] = []
    for raw in cast(list[dict[str, Any]], data.get("upstream", [])):
        groups.append(
            UpstreamGroup(
                name=str(raw["name"]),
                project=str(raw["project"]),
                version=str(raw["version"]),
                reference=str(raw["reference"]),
                files=[str(item) for item in cast(list[object], raw["files"])],
                allowed_instructions=frozenset(
                    str(item)
                    for item in cast(list[object], raw.get("allowed_instructions", []))
                ),
            )
        )
    return in_tree, groups


def target_for(path: Path) -> str:
    name = path.name
    if "x86_64" in name:
        return "x86_64-linux-musl"
    if "armv8" in name or "sve2" in name or "aarch64" in name:
        return "aarch64-linux-musl"
    raise ValueError(f"unknown assembly architecture: {path}")


def parse_sections(output: str) -> list[tuple[str, str, str]]:
    lines = output.splitlines()
    header_index = next(
        index for index, line in enumerate(lines) if "[Nr]" in line and "Name" in line
    )
    header = lines[header_index]
    cols = {
        key: header.index(key)
        for key in ("Name", "Type", "Address", "Off", "Size", "ES", "Flg", "Lk")
    }
    sections: list[tuple[str, str, str]] = []
    for line in lines[header_index + 1 :]:
        if not line.lstrip().startswith("["):
            continue
        name = line[cols["Name"] : cols["Type"]].strip()
        kind = line[cols["Type"] : cols["Address"]].strip()
        flags = line[cols["Flg"] : cols["Lk"]].strip()
        sections.append((name, kind, flags))
    return sections


def parse_symbols(output: str) -> list[tuple[str, str, str, str]]:
    lines = output.splitlines()
    header_index = next(
        index
        for index, line in enumerate(lines)
        if "Num:" in line and "Type" in line and "Bind" in line
    )
    header = lines[header_index]
    cols = {key: header.index(key) for key in ("Type", "Bind", "Vis", "Ndx", "Name")}
    symbols: list[tuple[str, str, str, str]] = []
    for line in lines[header_index + 1 :]:
        if not re.match(r"^\s*\d+:", line):
            continue
        kind = line[cols["Type"] : cols["Bind"]].strip()
        bind = line[cols["Bind"] : cols["Vis"]].strip()
        vis = line[cols["Vis"] : cols["Ndx"]].strip()
        ndx = line[cols["Ndx"] : cols["Name"]].strip()
        name = line[cols["Name"] :].strip()
        if name:
            symbols.append((kind, bind, vis, ndx + ":" + name))
    return symbols


def disassemble_mnemonics(output: str) -> list[tuple[str, str]]:
    mnemonics: list[tuple[str, str]] = []
    for line in output.splitlines():
        if not line.startswith((" ", "\t")):
            continue
        body = line.split("#", 1)[0].strip()
        if not body or body.endswith(":"):
            continue
        tokens = body.split()
        if not tokens:
            continue
        mnemonic = tokens[0]
        if mnemonic in PREFIXES and len(tokens) > 1:
            mnemonic = tokens[1]
        mnemonics.append((mnemonic, body))
    return mnemonics


def check_source_provenance(
    path: Path,
    upstream: dict[str, UpstreamGroup],
) -> list[str]:
    errors: list[str] = []
    rel = path.relative_to(ROOT).as_posix()
    head = "\n".join(path.read_text().splitlines()[:80])
    if "SPDX-License-Identifier:" not in head:
        errors.append(f"{rel}: missing SPDX license identifier")
    group = upstream.get(rel)
    if group is not None:
        if group.project not in head:
            errors.append(f"{rel}: missing upstream project marker {group.project!r}")
        if group.version not in head:
            errors.append(f"{rel}: missing upstream version marker {group.version!r}")
    return errors


def check_object(path: Path, obj: Path, allowed: frozenset[str]) -> list[str]:
    errors: list[str] = []
    rel = path.relative_to(ROOT).as_posix()
    arch = "x86_64" if "x86_64" in path.name else "aarch64"
    forbidden = (FORBIDDEN_X86 if arch == "x86_64" else FORBIDDEN_ARM) - allowed

    sections = parse_sections(
        subprocess.check_output([tool("llvm-readelf"), "-SW", str(obj)], text=True)
    )
    stack_present = False
    for name, kind, flags in sections:
        if name == ".note.GNU-stack":
            stack_present = True
            if "X" in flags:
                errors.append(f"{rel}: .note.GNU-stack is executable")
        if "W" in flags and "X" in flags:
            errors.append(f"{rel}: section {name} is writable and executable")
    if not stack_present:
        errors.append(f"{rel}: missing .note.GNU-stack section")

    symbols = parse_symbols(
        subprocess.check_output([tool("llvm-readelf"), "-sW", str(obj)], text=True)
    )
    for kind, bind, vis, encoded in symbols:
        ndx, name = encoded.split(":", 1)
        if bind not in {"GLOBAL", "WEAK", "UNIQUE"}:
            continue
        if ndx == "UND":
            if not name.startswith(PREFIX):
                errors.append(f"{rel}: undefined external symbol {name}")
            continue
        if not name.startswith(PREFIX):
            errors.append(f"{rel}: global symbol {name} lacks {PREFIX} prefix")
        if vis != "HIDDEN":
            errors.append(
                f"{rel}: global symbol {name} has visibility {vis}, want HIDDEN"
            )

    disasm = subprocess.check_output(
        [
            tool("llvm-objdump"),
            "--disassemble",
            "--no-show-raw-insn",
            "--no-leading-addr",
            str(obj),
        ],
        text=True,
    )
    for mnemonic, instruction in disassemble_mnemonics(disasm):
        if mnemonic == "<unknown>" or "<unknown>" in instruction:
            errors.append(f"{rel}: undecodable instruction {instruction}")
            continue
        base = (
            mnemonic[:-1] if arch == "x86_64" and mnemonic[-1] in "bwlq" else mnemonic
        )
        if arch == "aarch64" and mnemonic in {"mrs", "msr"}:
            lower = instruction.lower()
            if not any(register in lower for register in ALLOWED_SYSTEM_REGISTERS):
                errors.append(f"{rel}: forbidden instruction {instruction}")
            continue
        if (
            arch == "x86_64"
            and base in {"mov", "movq", "movl", "movw", "movb"}
            and re.search(r"%\s*(?:cr|dr)\d", instruction)
        ):
            errors.append(f"{rel}: forbidden instruction {instruction}")
            continue
        if mnemonic in forbidden or base in forbidden:
            errors.append(f"{rel}: forbidden instruction {instruction}")
    return errors


def main() -> int:
    tools = {name: tool(name) for name in ("zig", "llvm-readelf", "llvm-objdump")}
    in_tree, groups = load_manifest()
    upstream = {path: group for group in groups for path in group.files}
    listed = list(in_tree) + [path for group in groups for path in group.files]
    if len(listed) != len(set(listed)):
        print("check-asm: duplicate file in tools/asm_sources.toml", file=sys.stderr)
        return 1
    actual = sorted(
        path.relative_to(ROOT).as_posix()
        for path in ASM_DIR.iterdir()
        if path.is_file()
    )
    missing = sorted(set(listed) - set(actual))
    extra = sorted(set(actual) - set(listed))
    if missing or extra:
        for path in missing:
            print(f"check-asm: manifest names missing file {path}", file=sys.stderr)
        for path in extra:
            print(f"check-asm: unclassified file in src/asm: {path}", file=sys.stderr)
        return 1

    errors: list[str] = []
    for rel in listed:
        path = ROOT / rel
        if path.suffix == ".S":
            errors.extend(check_source_provenance(path, upstream))
    for rel in sorted(actual):
        path = ROOT / rel
        if path.suffix != ".S":
            continue
        group = upstream.get(rel)
        allowed = group.allowed_instructions if group is not None else frozenset()
        target = target_for(path)
        with tempfile.TemporaryDirectory(prefix="crypto-check-asm-") as tmp:
            obj = Path(tmp) / f"{path.name}.o"
            result = subprocess.run(
                [
                    tools["zig"],
                    "cc",
                    "-target",
                    target,
                    "-c",
                    str(path),
                    "-o",
                    str(obj),
                ],
                capture_output=True,
                text=True,
                check=False,
            )
            if result.returncode != 0:
                errors.append(
                    f"{rel}: failed to assemble for {target}: {result.stderr.strip()}"
                )
                continue
            errors.extend(check_object(path, obj, allowed))
    if errors:
        for error in errors:
            print(f"check-asm: {error}", file=sys.stderr)
        return 1
    print(
        f"check-asm: {len(actual)} files, "
        f"{len(upstream)} upstream, {len(in_tree)} in-tree, clean"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
