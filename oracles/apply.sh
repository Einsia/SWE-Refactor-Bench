#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <task-id> <output-dir>" >&2
  exit 1
fi

TASK="$1"
OUT="$2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ORIG="$ROOT/tasks/$TASK/environment/original.tar.gz"
PATCH="$ROOT/oracles/$TASK/solution.patch.gz"

if [ ! -f "$ORIG" ]; then
  echo "Missing original archive: $ORIG" >&2
  exit 1
fi
if [ ! -f "$PATCH" ]; then
  echo "Missing oracle patch: $PATCH" >&2
  exit 1
fi
if [ -e "$OUT" ]; then
  echo "Output path already exists: $OUT" >&2
  exit 1
fi

mkdir -p "$OUT"
python3 - "$ORIG" "$OUT" << 'PY'
import shutil, sys, tarfile, tempfile
from pathlib import Path

orig, dest = Path(sys.argv[1]), Path(sys.argv[2])
with tarfile.open(orig, "r:*") as tf:
    names = [m.name.lstrip("./") for m in tf.getmembers() if m.name.lstrip("./")]
    tops = {n.split("/", 1)[0] for n in names}
    at_root = any("/" not in n for n in names if not n.endswith("/"))
    if len(tops) == 1 and not at_root:
        prefix = next(iter(tops))
        tmp = Path(tempfile.mkdtemp(dir=dest.parent))
        try:
            tf.extractall(tmp)
            for item in (tmp / prefix).iterdir():
                shutil.move(str(item), str(dest / item.name))
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
    else:
        tf.extractall(dest)
PY

rm -rf "$OUT/.git"
gzip -dc "$PATCH" | (cd "$OUT" && git apply --unsafe-paths --whitespace=nowarn -)
echo "Reconstructed $TASK at $OUT"
