<p align="center"><img src="assets/profile.jpg" width="240" alt="omega-mrmoe emblem" /></p>

# omega-mrmoe

**Multi-Rate Mixture-of-Experts (`MR-MoE`) in 100% Pure Seeded Omega (`OM-2`) + Lean 4**

> **Zero-Ask Open Source:** Nothing for sale. No login, no account, no telemetry, no cookies, no C/GCC, no CUDA, and no runtime Python. Every claim below can be checked offline on your own machine in seconds.

## What This Unlocks for You

Most large language models spend the exact same compute on an easy filler word ("the", "of") as on a hard logical turn (a nested bracket, a sign flip, or a variable swap). Standard Mixture-of-Experts helps, yet running slow high-capacity experts on a fixed synchronous cadence (say, every 16th token) creates a brutal **4.41× latency spike** every time every tier fires at once — like a highway toll plaza where all 16 lanes slam shut together every 16 cars.

**`omega-mrmoe`** solves four structural failure modes of Multi-Rate Mixture-of-Experts with machine-checked Lean 4 proofs (`14/14` theorems, `0 sorry`, `0 native_decide`, `4/4` broken-model refutations) and a standalone pure seeded Omega (`OM-2`) 262,144-step falsification collider:

1. **Zero-Jitter Async Causal-Lag Pipelining:** Instead of waiting for slow experts to stall token 16 (`9.00 GB` burst -> `32.97 ms` on `273 GB/s` LPDDR5x), the slow and medium experts stream continuously one causal slice per token (`delta > 0`), locking memory traffic to a flat **`2.0390625 GB/token`** (`7.47 ms`, `133.9 tok/s` analytical bandwidth model) with **`0` bytes of jitter** — eliminating the `128/29 = 4.41×` sync-16 stall.
2. **100% Exact State Tracking via `OM4` Orthogonal Rotors + Causal RG Gating:** An additive frozen vector cannot flip signs in both directions (`+1 -> -1` and `-1 -> +1`), collapsing to `11.02%` accuracy on non-abelian Dyck-4 + variable-swap tracking. Replacing it with 4×4 `OM4` orthogonal signed rotors (`H_4^T H_4 = 4 I_4`) triggered by causal prediction-error gating achieves **`262,144 / 262,144` (`100.00%`)** exact state tracking across `4,096` sequences.
3. **100%-Occupied 128-Wide Compaction (`16×` Fewer Launches):** Causal prefix-sum compaction packs `512` sparse slow-expert triggers across `8,192` tokens into `4` dense `128`-wide tiles (`100%` occupancy vs `6.25%` ragged) without ever peeking at future tokens.
4. **Zero-Drift Reversible Memory (`0 ULP` across 1,024 Steps):** Exact integer `OM4` Feistel layers invert **`4,096 / 4,096`** sequences across `1,024` steps with **`0 ULP` drift** (honestly accounting for the exact `4/3` = `+33.33%` backward recompute FLOPs), whereas `BF16` loses least-significant bits on **`4,096 / 4,096`** sequences.

---

## Verify It Yourself Today

One command runs the full static `.om` hazard audit (`omega-inspector scan --strict`), compiles and runs the pure-`OM-2` 262,144-step collider + 6 negative controls, re-emits and bit-exact checks the 672-byte `OMSC01` proof capsule, tests 1-bit tamper rejection (`rc=61`), checks all 14 Lean 4 theorems, and verifies every SHA-256 checksum:

```sh
sh verify.sh
```

To inspect the standalone capsule directly with [`omega-inspector`](https://github.com/drakestapleton/omega-inspector):

```sh
omega-inspector scan src/omsci_mrmoe_collider.om --strict --json
omega-inspector verify-capsule paper/oz_mrmoe.omp --json
shasum -a 256 -c docs/evidence/SHA256SUMS.txt
```

---

## Verified Receipts vs. Honest Boundaries

### Verified Locally & Cross-Platform (MacBook Apple Silicon + DGX Spark Grace AArch64)

| Verification Gate | Verified Result | Negative Controls Refuted |
|---|---|---|
| **Static Pure-`OM-2` Purity** (`src/*.om`) | `3/3` files `CLEAN` (`rc=0`, zero `.c`/`.h`/`gcc`/CUDA) | `zeon_retry_trap=0`, `unbounded_while=0`, `nested_new=0`, `call_cycles=0` |
| **Pillar 1 (`G1_bw_causal_lag`)** | Sync-16 spike `9,000,000,000` bytes (`4.41×`) vs Async `2,039,062,500` bytes (`0` bytes jitter) | Acausal zero-lag `delta=0` self-dependency cycle refused (`acausal_refused=1`) |
| **Pillar 2 (`G2_dyck4_varswap`)** | `OM4` Rotor + Causal RG: **`262,144 / 262,144` (`100.00%`)**, `65,465` exact fires | Frozen Vector `E1` collapsed (`28,897 / 262,144 = 11.02%`); Random Firing `E3` (`162,098 / 262,144 = 61.84%`); Raw Shift (`32,819` false alarms) |
| **Pillar 3 (`G3_prefix128_compact`)** | `512 / 8,192` triggers -> `4` dense `128`-wide tiles (`100%` occ vs `6.25%` ragged, `16×` fewer tiles) | Non-causal window top-1 future-token leak caught (`noncausal_topk_leaked=1`) |
| **Pillar 4 (`G4_om4_feistel_1024`)** | `OM4` exact integer Feistel: **`4,096 / 4,096`** exact inversions across `1,024` steps (`0 ULP` drift, exact `4/3` FLOP accounting) | `BF16` LSB absorption corrupted **`4,096 / 4,096`** sequences |
| **Cross-Platform Parity (`paper/oz_mrmoe.omp`)** | Bit-identical 672-byte `OMSC01` SHA-256 `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` (`x0=0x86d99b813870c40b`, `root=0x11029e67389855be`, `digest=0xf77a6b7b8e8700b8`) on MacBook (`137.9 ms`, `1,901 ksteps/s`) and DGX Spark (`163.2 ms`, `1,606 ksteps/s`) | 1-bit tamper at byte `192` rejected with `rc=61` (`0` bytes emitted) by both `omsci_oz_mrmoe_publish` and `omega-inspector verify-capsule` |
| **Formal Lean 4 (`proofs/MrMoeProofs.lean`)** | `14/14` theorems verified on Lean `4.32.2` (MacBook) & Lean `4.36.0` (DGX Spark), `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]` (`8/14` axiom-free `[]`, `2` `[propext]`, `3` `[propext, Quot.sound]`, `1` `[propext, Classical.choice, Quot.sound]`) | `4/4` broken-model refutations (`neg_ctrl_acausal_zero_lag_cycle`, `neg_ctrl_noncausal_topk_peeks_future`, `neg_ctrl_bf16_feistel_absorbs_lsb`, `neg_ctrl_isoflop_underreport`) |

### What Is NOT Built / NOT Qualified Yet (Honest Boundaries)

- **Live Accelerator Silicon Training & Serving of Full 16B MR-MoE Weights:** **`NOT_RUN`**. All `273 GB/s` LPDDR5x bandwidth figures (`7.47 ms`, `133.9 tok/s`, `7.45×` vs `OM4 Dense 27B`, `13.24×` vs `FP8 Dense 27B`) and `128`-wide tile occupancy calculations are exact rational identities proven in `proofs/MrMoeProofs.lean` and falsification-tested over `262,144` CPU transitions in `src/omsci_mrmoe_collider.om`. No live GPU tensor-core forward/backward training run of a 16B MR-MoE checkpoint is claimed here (`gpu_verdict: NOT_RUN`).
- **Natural-Language Perplexity Benchmarks:** **`NOT_RUN`**. Pillar 2 evaluates synthetic non-abelian Dyck-4 + 4-register variable reassignment sequences where ground-truth exact state is decidable, not open-domain language modeling perplexity.

### Lean 4 Audit Metadata (2026-11-28 Standards)

```yaml
audit_metadata:
  sorry_count: 0
  native_decide_count: 0
  axioms: [propext, Classical.choice, Quot.sound]
  broken_model_controls: [neg_ctrl_acausal_zero_lag_cycle, neg_ctrl_noncausal_topk_peeks_future, neg_ctrl_bf16_feistel_absorbs_lsb, neg_ctrl_isoflop_underreport]
```

---

## Publication & Provenance

- **Published Paper (Live Zenodo DOI):** [10.5281/zenodo.24730141](https://zenodo.org/records/24730141) (Version `1.0.1`, Concept DOI `10.5281/zenodo.24665123`)
- **Upstream Compendium:** Extracted cleanly from [`omega-principia`](https://interplane.io/drakestapleton/omega-principia) (Paper #15, Owl Library of Liberty)
- **Compiler:** Pure Seeded Omega (`omc`, [`omega-mv`](https://interplane.io/drakestapleton/omega-mv))
- **Author:** M. Drake Stapleton (ORCID [0009-0002-6890-7111](https://orcid.org/0009-0002-6890-7111))

## Repository Layout

```text
omega-mrmoe/
├── LICENSE                         # Canonical Apache-2.0 WITH LLVM-exception
├── NOTICE                          # Section 6 trademark notice
├── verify.sh                       # One-command MacBook / Linux AArch64 verification & tamper gate
├── gate_oz_mrmoe.sh                # Original OMSC01 manuscript + SHA-256 gate
├── src/
│   ├── omsci_mrmoe_collider.om     # Pure OM-2 262,144-step MR-MoE collider + 672-byte capsule engine
│   ├── omsci_oz_mrmoe_publish.om   # Pure OM-2 verified capsule-to-LaTeX/metadata translator
│   └── omsci_core.om               # Pure OM-2 OMSC01 capsule verifier
├── proofs/
│   └── MrMoeProofs.lean            # 14 kernel-verified Lean 4 theorems (10 invariants + 4 neg_ctrl_*)
├── paper/
│   ├── oz_mrmoe.omp                # 672-byte 3-node bit-exact OMSC01 proof capsule
│   ├── oz_mrmoe.pdf                # Formal published manuscript
│   ├── oz_mrmoe.tex                # Generated LaTeX source
│   ├── oz_mrmoe.zenodo.json        # Zenodo publication metadata
│   ├── oz_mrmoe.cff                # CITATION.cff metadata
│   ├── oz_mrmoe.publication.json   # Live DOI 10.5281/zenodo.24730141 receipt
│   └── oz_mrmoe_SHA256SUMS.txt     # Upstream paper bundle SHA-256 manifest
├── receipts/
│   ├── MRMOE_PRINCIPIA_RECEIPT.md  # Original principia collider receipt
│   └── wolfram_oz_mrmoe_checks.md  # Exact rational identity audit table
└── docs/evidence/
    ├── VERIFICATION_RECEIPT.md     # Cross-platform MacBook + Spark audit log & Lean metadata
    └── SHA256SUMS.txt              # Repo-root SHA-256 manifest
```

## License

Licensed under **`Apache-2.0 WITH LLVM-exception`** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
