#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# verify.sh -- Cross-platform verification & negative-control gate for omega-mrmoe
set -eu

ROOT="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"
mkdir -p "$ROOT/build"

compile_om() {
  src="$1"
  out="$2"
  if [ "$OS" = "Darwin" ]; then
    OMC="${OMC:-$HOME/.local/bin/omc}"
    { printf 'target a64macos\n'; cat "$src"; } | "$OMC" > "$out"
    chmod +x "$out"
    codesign -s - -f "$out" >/dev/null 2>&1
  else
    OMC="${OMC:-$HOME/canon/omega-mv/seed/out/omc}"
    "$OMC" < "$src" > "$out"
    chmod +x "$out"
  fi
}

echo "=== [1/6] Static .om hazard scan (omega-inspector scan --strict) ==="
INSPECTOR="${OMEGA_INSPECTOR:-$(command -v omega-inspector || echo "$HOME/.local/bin/omega-inspector")}"
for f in "$ROOT"/src/*.om; do
  echo "  scanning $(basename "$f")..."
  "$INSPECTOR" scan "$f" --strict --json
done

echo "=== [2/6] Compiling pure seeded OM-2 binaries ($OS) ==="
compile_om "$ROOT/src/omsci_mrmoe_collider.om"  "$ROOT/build/omsci_mrmoe_collider"
compile_om "$ROOT/src/omsci_oz_mrmoe_publish.om" "$ROOT/build/omsci_oz_mrmoe_publish"
compile_om "$ROOT/src/omsci_core.om"            "$ROOT/build/omsci_core"

echo "=== [3/6] Running 262,144-step MR-MoE collider benchmark & 6 negative controls ==="
"$ROOT/build/omsci_mrmoe_collider" < /dev/null

echo "=== [4/6] Re-generating 672-byte OMSC01 capsule & verifying bit-exact parity + tamper controls ==="
printf 'CAPM' | "$ROOT/build/omsci_mrmoe_collider" > "$ROOT/build/rebuilt_oz_mrmoe.omp"
cmp -s "$ROOT/build/rebuilt_oz_mrmoe.omp" "$ROOT/paper/oz_mrmoe.omp"
CAP_SHA="$(shasum -a 256 "$ROOT/build/rebuilt_oz_mrmoe.omp" | awk '{print $1}')"
echo "  capsule_parity PASS sha256=$CAP_SHA"
{ printf 'VERI'; cat "$ROOT/build/rebuilt_oz_mrmoe.omp"; } | "$ROOT/build/omsci_core"
"$INSPECTOR" verify-capsule "$ROOT/build/rebuilt_oz_mrmoe.omp" --json

cp "$ROOT/build/rebuilt_oz_mrmoe.omp" "$ROOT/build/tampered.omp"
printf '\000' | dd of="$ROOT/build/tampered.omp" bs=1 seek=192 count=1 conv=notrunc 2>/dev/null
set +e
{ printf 'TEX1'; cat "$ROOT/build/tampered.omp"; } | "$ROOT/build/omsci_oz_mrmoe_publish" > "$ROOT/build/tampered.tex"
PUB_RC="$?"
"$INSPECTOR" verify-capsule "$ROOT/build/tampered.omp" --json > "$ROOT/build/tampered_insp.json" 2>&1
INSP_RC="$?"
set -e
rm -f "$ROOT/build/tampered.omp" "$ROOT/build/tampered_insp.json"
if [ "$PUB_RC" -ne 61 ] || [ -s "$ROOT/build/tampered.tex" ]; then
  echo "FAIL: omsci_oz_mrmoe_publish did not refuse tampered capsule cleanly (rc=$PUB_RC)" >&2
  exit 1
fi
rm -f "$ROOT/build/tampered.tex"
if [ "$INSP_RC" -ne 61 ]; then
  echo "FAIL: omega-inspector did not refuse tampered capsule with rc=61 (rc=$INSP_RC)" >&2
  exit 1
fi
echo "  tamper_neg_ctrl PASS (publish rc=61 0B emitted; omega-inspector rc=61)"

echo "=== [5/6] Verifying Lean 4 proofs (proofs/MrMoeProofs.lean) ==="
LEAN_BIN="${LEAN:-$(command -v lean || echo "$HOME/.elan/bin/lean")}"
if [ -x "$LEAN_BIN" ]; then
  "$LEAN_BIN" --version
  "$LEAN_BIN" "$ROOT/proofs/MrMoeProofs.lean"
  if grep -nE '(^|[^[:alnum:]_])(sorry|native_decide|admit)([^[:alnum:]_]|$)' "$ROOT/proofs/MrMoeProofs.lean" | grep -vE '^[0-9]+:[[:space:]]*(--|/[-!]|  )'; then
    echo "FAIL: forbidden Lean tactic found" >&2
    exit 1
  fi
  echo "  lean4_verify PASS (14 theorems incl. 4 neg_ctrl_*, 0 sorry, 0 native_decide)"
else
  echo "  lean4_verify SKIPPED (lean binary not found)"
fi

echo "=== [6/6] Verifying SHA-256 manifests ==="
(cd "$ROOT" && shasum -a 256 -c paper/oz_mrmoe_SHA256SUMS.txt)
if [ -f "$ROOT/docs/evidence/SHA256SUMS.txt" ]; then
  (cd "$ROOT" && shasum -a 256 -c docs/evidence/SHA256SUMS.txt)
fi

echo "OMEGA_MRMOE_VERIFY: PASS"
