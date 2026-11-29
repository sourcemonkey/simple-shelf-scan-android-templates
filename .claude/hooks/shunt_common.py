"""Shared helpers for the shunt-lite hooks (Python 3.6+, standard library only).

Modes (switch files in <project>/.claude/):
  shunt-off  -> everything passes (highest priority)
  shunt-on   -> saving mode: ordinary code is also checked with the strict limits
  (neither)  -> default: only logs / generated files (strict limits) and very
                large files (relaxed limits) are stopped

Limits (env, set in .claude/settings.json "env"):
  SHUNT_MIN_LINES / SHUNT_MAX_BYTES    strict limits   (default 350 lines / 50 KB)
  SHUNT_AUTO_LINES / SHUNT_AUTO_BYTES  relaxed limits  (default 2000 lines / 200 KB)
  SHUNT_LOG_PATTERNS                   comma-separated file-name patterns treated
                                       as logs / generated files
"""

import fnmatch
import json
import os
import sys

# File types the Read tool handles natively (images, PDFs, notebooks): never block.
SKIP_EXTENSIONS = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".ico", ".tif", ".tiff",
    ".pdf", ".ipynb",
}

DEFAULT_LOG_PATTERNS = (
    "*.log,*.log.*,*.out,*.min.js,*.min.css,*.map,*.lock,"
    "package-lock.json,composer.lock,yarn.lock,pnpm-lock.yaml"
)


def _int_env(name, default):
    try:
        return int(os.environ.get(name, default))
    except ValueError:
        return default


MIN_LINES = _int_env("SHUNT_MIN_LINES", 350)
MAX_BYTES = _int_env("SHUNT_MAX_BYTES", 50000)
AUTO_LINES = _int_env("SHUNT_AUTO_LINES", 2000)
AUTO_BYTES = _int_env("SHUNT_AUTO_BYTES", 200000)
LOG_PATTERNS = [
    p.strip() for p in os.environ.get("SHUNT_LOG_PATTERNS", DEFAULT_LOG_PATTERNS).split(",")
    if p.strip()
]


def defer_to_project_copy():
    """A user-level copy steps aside when the project ships its own copy of this
    hook (registered in the project's .claude/settings.json), so it runs once."""
    project_dir = os.environ.get("CLAUDE_PROJECT_DIR")
    if not project_dir:
        return
    me = os.path.realpath(sys.argv[0])
    mine = os.path.join(project_dir, ".claude", "hooks", os.path.basename(me))
    if os.path.isfile(mine) and os.path.realpath(mine) != me:
        sys.exit(0)


def load_input():
    """Read the hook JSON from stdin. Any problem -> let the tool call through."""
    defer_to_project_copy()
    try:
        data = json.load(sys.stdin)
    except Exception:
        sys.exit(0)
    if not isinstance(data, dict):
        sys.exit(0)
    return data


class Context:
    """Who is calling and which mode is active."""

    def __init__(self, data):
        project_dir = os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or os.getcwd()
        flag_dir = os.path.join(project_dir, ".claude")
        self.off = os.path.exists(os.path.join(flag_dir, "shunt-off"))
        self.saving = os.path.exists(os.path.join(flag_dir, "shunt-on"))
        agent = data.get("agent_type") or ""
        self.is_bulk_reader = agent == "bulk-reader"
        # Any other subagent: it can't call bulk-reader, so only logs /
        # generated files are checked, and the message says how to read them.
        self.is_other_agent = bool(agent) and not self.is_bulk_reader

    @property
    def skip_all(self):
        return self.off or self.is_bulk_reader

    @property
    def mode_label(self):
        return "節約モード" if self.saving else "通常モード"


def is_log_like(path):
    name = os.path.basename(path)
    return any(fnmatch.fnmatch(name, p) for p in LOG_PATTERNS)


def limits_for(path, ctx):
    """Return (max_lines, max_bytes, kind) for this file, or None = never block."""
    if os.path.splitext(path)[1].lower() in SKIP_EXTENSIONS:
        return None
    if is_log_like(path):
        return MIN_LINES, MAX_BYTES, "log"
    if ctx.is_other_agent:
        return None  # ordinary code: other subagents read freely
    if ctx.saving:
        return MIN_LINES, MAX_BYTES, "code"
    return AUTO_LINES, AUTO_BYTES, "code"


def is_binary(path):
    try:
        with open(path, "rb") as f:
            return b"\0" in f.read(8192)
    except OSError:
        return True


def file_stats(path, byte_limit):
    """Return (bytes, lines). lines is None when the file is bigger than
    byte_limit (no need to count: it is too big either way)."""
    size = os.path.getsize(path)
    if size > byte_limit:
        return size, None
    lines = 0
    last = b"\n"
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 16), b""):
            lines += chunk.count(b"\n")
            last = chunk[-1:]
    if size and last != b"\n":
        lines += 1
    return size, lines


def avg_line_bytes(path, sample=1 << 16):
    """Average bytes per line, estimated from the start of the file."""
    with open(path, "rb") as f:
        head = f.read(sample)
    return max(1, len(head) // max(1, head.count(b"\n")))


def over(lines, size, max_lines, max_bytes):
    return size > max_bytes or (lines is not None and lines > max_lines)


def describe(size, lines):
    kb = size / 1000
    return "{} 行 / {:.0f} KB".format(lines, kb) if lines is not None else "{:.0f} KB".format(kb)


def limit_label(max_lines, max_bytes):
    return "{} 行 / {} KB".format(max_lines, max_bytes // 1000)


def block(message):
    """Exit code 2 blocks the tool call; stderr is shown to Claude."""
    sys.stderr.write(message.strip() + "\n")
    sys.exit(2)
