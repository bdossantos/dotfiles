#!/usr/bin/env python3
"""Verify the pinned mise version in Makefile matches CI."""

from __future__ import annotations

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
MAKEFILE = ROOT / "Makefile"
CI_WORKFLOW = ROOT / ".github/workflows/ci.yml"

MAKEFILE_RE = re.compile(r"mise-v([0-9]+\.[0-9]+\.[0-9]+)-")
CI_RE = re.compile(
  r"uses:\s+jdx/mise-action@[^\n]+\n\s+with:\s*\n(?:\s+[^\n]+\n)*?\s+version:\s*['\"]?([0-9]+\.[0-9]+\.[0-9]+)['\"]?"
)


def main() -> int:
  makefile_text = MAKEFILE.read_text(encoding="utf-8")
  ci_text = CI_WORKFLOW.read_text(encoding="utf-8")

  mk_versions = set(MAKEFILE_RE.findall(makefile_text))
  ci_versions = set(CI_RE.findall(ci_text))

  if len(mk_versions) != 1:
    print(
      f"ERROR: Expected 1 mise version in Makefile, found: {sorted(mk_versions)}",
      file=sys.stderr,
    )
    return 1

  if len(ci_versions) != 1:
    print(
      f"ERROR: Expected 1 mise version in .github/workflows/ci.yml, "
      f"found: {sorted(ci_versions)}",
      file=sys.stderr,
    )
    return 1

  mk_ver = next(iter(mk_versions))
  ci_ver = next(iter(ci_versions))
  if mk_ver != ci_ver:
    print(
      f"ERROR: mise version mismatch: Makefile pins {mk_ver}, "
      f".github/workflows/ci.yml pins {ci_ver}",
      file=sys.stderr,
    )
    return 1

  return 0


if __name__ == "__main__":
  raise SystemExit(main())
