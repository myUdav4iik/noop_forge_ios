#!/usr/bin/env python3
"""Take the fork's removals after an upstream merge.

ryanbr/noop still carries paths this fork removed on purpose (`Tools/fork_removed_paths.txt`: the Android app,
its workflows and its core bridge, removed 2026-12-15). A merge brings them back two ways: upstream modified one
(a delete/modify conflict) or added a file beneath a removed directory (merged cleanly, so nothing stops it).
This script finds both and, with --apply, removes them from the index and the working tree. It prints the
remaining unmerged paths, which are real conflicts to resolve by hand.

    git merge upstream/main
    Tools/resolve-upstream-merge.py            # dry run: what would be removed, what is left
    Tools/resolve-upstream-merge.py --apply

`.github/workflows/sync-upstream.yml` runs it after its weekly merge. Exit status 0 means nothing is left
unmerged; 1 means a conflict outside the removed paths remains.
"""
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LIST = ROOT / "Tools/fork_removed_paths.txt"


def read_entries(text: str) -> list[str]:
    """The listed paths, without comments and blank lines."""
    entries = []
    for line in text.splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            if line.startswith("/") or ".." in line.split("/"):
                raise ValueError(f"{line}: list repository-relative paths only")
            entries.append(line)
    return entries


def is_removed(path: str, entries: list[str]) -> bool:
    """Whether `path` is a listed file or lies under a listed directory."""
    return any(path == e or (e.endswith("/") and path.startswith(e)) for e in entries)


def plan(index_paths: set[str], unmerged: set[str], entries: list[str]) -> tuple[list[str], list[str]]:
    """(paths to remove, unmerged paths left to resolve by hand)."""
    remove = sorted(p for p in index_paths | unmerged if is_removed(p, entries))
    by_hand = sorted(p for p in unmerged if not is_removed(p, entries))
    return remove, by_hand


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def main() -> int:
    apply = "--apply" in sys.argv[1:]
    entries = read_entries(LIST.read_text(encoding="utf-8"))
    roots = sorted({e.rstrip("/") for e in entries})
    index_paths = set(git("ls-files", "--", *roots).splitlines())
    unmerged = set(git("diff", "--name-only", "--diff-filter=U").splitlines())
    remove, by_hand = plan(index_paths, unmerged, entries)
    for path in remove:
        print(f"{'removed' if apply else 'would remove'}: {path}")
        if apply:
            git("rm", "-q", "--cached", "--ignore-unmatch", "--", path)
            (ROOT / path).unlink(missing_ok=True)
    if not remove:
        print("no path the fork removed came back")
    for path in by_hand:
        print(f"resolve by hand: {path}")
    return 1 if by_hand else 0


if __name__ == "__main__":
    sys.exit(main())
