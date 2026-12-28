#!/usr/bin/env python3
"""Verify Neovim plugin commits in Lua specs match lazy-lock.json."""

from __future__ import annotations

import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
LOCK_FILE = ROOT / ".config/nvim/lazy-lock.json"
LAZY_BOOTSTRAP = ROOT / ".config/nvim/lua/config/lazy.lua"
PLUGINS_DIR = ROOT / ".config/nvim/lua/plugins"

REPO_RE = re.compile(r'["\']([A-Za-z0-9_.-]+/([A-Za-z0-9_.-]+))["\']')
COMMIT_RE = re.compile(r'\bcommit\s*=\s*["\']([0-9a-f]{7,40})["\']')
NAME_RE = re.compile(r'\bname\s*=\s*["\']([^"\']+)["\']')
LAZY_CHECKOUT_RE = re.compile(
  r'"checkout",\s*"([0-9a-f]{7,40})"'
)


def strip_lua_comments(text: str) -> str:
  lines = []
  for line in text.splitlines():
    in_quote = None
    out = []
    i = 0
    while i < len(line):
      ch = line[i]
      if in_quote:
        out.append(ch)
        if ch == "\\" and i + 1 < len(line):
          i += 1
          out.append(line[i])
        elif ch == in_quote:
          in_quote = None
      else:
        if ch in ('"', "'"):
          in_quote = ch
          out.append(ch)
        elif ch == "-" and i + 1 < len(line) and line[i + 1] == "-":
          break
        else:
          out.append(ch)
      i += 1
    lines.append("".join(out))
  return "\n".join(lines)


def extract_top_level_tables(text: str) -> list[str]:
  """Extract plugin spec table chunks from a Lua plugin file."""
  cleaned = strip_lua_comments(text)
  tables: list[str] = []
  depth = 0
  start = -1
  in_quote = None
  i = 0
  while i < len(cleaned):
    ch = cleaned[i]
    if in_quote:
      if ch == "\\" and i + 1 < len(cleaned):
        i += 2
        continue
      if ch == in_quote:
        in_quote = None
    else:
      if ch in ('"', "'"):
        in_quote = ch
      elif ch == "{":
        depth += 1
        if depth == 2:
          start = i
      elif ch == "}":
        if depth == 2 and start != -1:
          tables.append(cleaned[start : i + 1])
          start = -1
        depth -= 1
    i += 1

  # Also handle single-spec files like `return { "owner/repo", commit = "..." }`
  if not any(COMMIT_RE.search(t) for t in tables) and COMMIT_RE.search(cleaned):
    tables.append(cleaned)
  return tables


def parse_lua_pins() -> tuple[dict[str, tuple[str, Path]], list[str]]:
  pins: dict[str, tuple[str, Path]] = {}
  errors: list[str] = []

  for lua_file in sorted(PLUGINS_DIR.glob("*.lua")):
    text = lua_file.read_text(encoding="utf-8")
    for block in extract_top_level_tables(text):
      commit_match = COMMIT_RE.search(block)
      if not commit_match:
        continue
      repo_match = REPO_RE.search(block)
      if not repo_match:
        continue
      name_match = NAME_RE.search(block)
      plugin_name = name_match.group(1) if name_match else repo_match.group(2)
      commit = commit_match.group(1)
      rel = lua_file.relative_to(ROOT)
      if plugin_name in pins and pins[plugin_name][0] != commit:
        errors.append(
          f"Duplicate conflicting pin for {plugin_name}: "
          f"{pins[plugin_name][1]} ({pins[plugin_name][0]}) vs "
          f"{rel} ({commit})"
        )
      pins[plugin_name] = (commit, rel)

  return pins, errors


def main() -> int:
  lock = json.loads(LOCK_FILE.read_text(encoding="utf-8"))
  pins, errors = parse_lua_pins()

  # Check lazy.nvim bootstrap pin
  if "lazy.nvim" in lock:
    lazy_text = LAZY_BOOTSTRAP.read_text(encoding="utf-8")
    lazy_match = LAZY_CHECKOUT_RE.search(lazy_text)
    lock_commit = lock["lazy.nvim"]["commit"]
    if not lazy_match:
      errors.append(
        f"Could not find lazy.nvim checkout commit in "
        f"{LAZY_BOOTSTRAP.relative_to(ROOT)}"
      )
    elif lazy_match.group(1) != lock_commit:
      errors.append(
        f"lazy.nvim commit mismatch: "
        f"{LAZY_BOOTSTRAP.relative_to(ROOT)} has {lazy_match.group(1)}, "
        f"lazy-lock.json has {lock_commit}"
      )

  # Check every locked plugin is pinned to the same commit in Lua
  for name, entry in sorted(lock.items()):
    if name == "lazy.nvim":
      continue
    lock_commit = entry["commit"]
    if name not in pins:
      errors.append(
        f"{name} ({lock_commit}) is in lazy-lock.json "
        f"but has no matching pin in .config/nvim/lua/plugins/"
      )
    elif pins[name][0] != lock_commit:
      errors.append(
        f"{name} commit mismatch: {pins[name][1]} has {pins[name][0]}, "
        f"lazy-lock.json has {lock_commit}"
      )

  # Check for stale Lua pins missing from lazy-lock.json
  for name, (commit, rel) in sorted(pins.items()):
    if name not in lock:
      errors.append(
        f"{name} ({commit}) is pinned in {rel} "
        f"but missing from lazy-lock.json"
      )

  if errors:
    for err in errors:
      print(f"ERROR: {err}", file=sys.stderr)
    return 1
  return 0


if __name__ == "__main__":
  raise SystemExit(main())
