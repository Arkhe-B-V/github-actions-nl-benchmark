#!/usr/bin/env bash
set -euo pipefail

LABEL="${1:-unknown}"
echo "=== Benchmark Run ($LABEL · $(nproc) vCPU) ==="

START_NS=$(date +%s%N)

# 1. Deterministic multi-core CPU checksum / compression benchmark (~80 MB synthetic payload)
python3 - << 'PY'
import hashlib, concurrent.futures, os

cores = os.cpu_count() or 2
def work(seed):
    buf = (f"arkhe-runners-bench-{seed}-" * 60000).encode()
    h = hashlib.sha256(buf)
    for _ in range(45):
        h = hashlib.sha256(h.digest() + buf[:65536])
    return h.hexdigest()[:12]

with concurrent.futures.ThreadPoolExecutor(max_workers=cores) as ex:
    res = list(ex.map(work, range(cores * 2)))
print(f"CPU/SHA256 parallel tasks ({cores} threads): {len(res)} completed")
PY

# 2. Disk I/O + tar.gz archive roundtrip
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
dd if=/dev/zero of="$WORK/blob.bin" bs=1M count=64 status=none
tar -czf "$WORK/blob.tar.gz" -C "$WORK" blob.bin
tar -xzf "$WORK/blob.tar.gz" -C "$WORK"

# 3. Docker Buildx smoke check (only when Docker daemon is present)
if docker info >/dev/null 2>&1; then
  mkdir -p "$WORK/ctx"
  cat << 'EOF' > "$WORK/ctx/Dockerfile"
FROM busybox:stable
RUN echo "arkhe-nl-build-ok" > /build.txt
EOF
  docker build -q -t arkhe-bench:test "$WORK/ctx" >/dev/null
  docker rmi -f arkhe-bench:test >/dev/null 2>&1 || true
  echo "Docker build smoke test: PASS"
fi

END_NS=$(date +%s%N)
ELAPSED_MS=$(( (END_NS - START_NS) / 1000000 ))
ELAPSED_S=$(python3 -c "print(f'{${ELAPSED_MS}/1000:.2f}')")

echo "Wall-clock benchmark duration ($LABEL): ${ELAPSED_S}s"
echo ""
echo "Per-minute cost comparison:"
echo "  GitHub-hosted ubuntu-latest (2/4 vCPU): \$0.006 - \$0.012 / min"
echo "  Arkhe Runners nl-2x (2 vCPU, 8 GB, NL):  €0.002 / min"
echo "  Arkhe Runners nl-4x (4 vCPU, 16 GB, NL): €0.004 / min"
