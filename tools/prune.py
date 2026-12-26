#!/usr/bin/env python3
"""Keeps only the Dart files the app really uses and reports missing imports.

Usage:
  python3 tools/prune.py          delete unused Dart files, then report
  python3 tools/prune.py --check  only report missing files (no deleting)
"""
import os
import re
import sys

PKG = "sonara"
IMPORT_RE = re.compile(r"""^\s*(?:import|export|part)\s+['"]([^'"]+)['"]""", re.M)
SKIP_DIRS = {".dart_tool", "build", "android", ".git", "ios", "node_modules"}


def dart_files(top):
    found = []
    for base, dirs, files in os.walk(top):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if name.endswith(".dart"):
                found.append(os.path.normpath(os.path.join(base, name)))
    return found


def resolve(importer, target):
    if target.startswith("dart:"):
        return None
    if target.startswith("package:"):
        prefix = "package:%s/" % PKG
        if not target.startswith(prefix):
            return None
        return os.path.normpath(os.path.join("lib", target[len(prefix):]))
    return os.path.normpath(os.path.join(os.path.dirname(importer), target))


def imports_of(path):
    try:
        with open(path, encoding="utf-8") as f:
            return IMPORT_RE.findall(f.read())
    except OSError:
        return []


def main():
    check_only = "--check" in sys.argv
    tests = dart_files("test") if os.path.isdir("test") else []
    roots = [p for p in ["lib/main.dart"] if os.path.exists(p)] + tests

    reachable = set()
    missing = {}
    stack = list(roots)
    while stack:
        cur = stack.pop()
        if cur in reachable:
            continue
        reachable.add(cur)
        for target in imports_of(cur):
            res = resolve(cur, target)
            if res is None:
                continue
            if os.path.exists(res):
                stack.append(res)
            else:
                missing.setdefault(res, set()).add(cur)

    if not check_only:
        removed = 0
        lib_files = dart_files("lib") if os.path.isdir("lib") else []
        for path in lib_files:
            if path not in reachable:
                print("removing unused: ./%s" % path)
                os.remove(path)
                removed += 1
        for path in dart_files("."):
            if not (path.startswith("lib" + os.sep) or path.startswith("test" + os.sep)):
                print("removing stray: ./%s" % path)
                os.remove(path)
                removed += 1
        print("removed %d file(s)" % removed)

    print("=============== MISSING FILES ===============")
    if not missing:
        print("none")
    for path in sorted(missing):
        users = ", ".join(sorted(missing[path]))
        print("MISSING %s  (needed by %s)" % (path, users))


if __name__ == "__main__":
    main()
