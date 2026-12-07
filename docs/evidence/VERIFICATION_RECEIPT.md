# `omega-mrmoe` Cross-Platform Verification Receipt

```yaml
audit_metadata:
  repo: omega-mrmoe
  doi: "10.5281/zenodo.24730141"
  author: "Stapleton, M. Drake"
  orcid: "0009-0002-6890-7111"
  license_sha256: "c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
  lean4:
    file: "proofs/MrMoeProofs.lean"
    theorem_count: 14
    sorry_count: 0
    native_decide_count: 0
    axioms: [propext, Classical.choice, Quot.sound]
    negative_control: "refuted (4/4 Lean 4 broken-model controls + 6/6 OM-2 collider controls + tamper rc=61)"
    broken_model_controls: [neg_ctrl_acausal_zero_lag_cycle, neg_ctrl_noncausal_topk_peeks_future, neg_ctrl_bf16_feistel_absorbs_lsb, neg_ctrl_isoflop_underreport]
  hardware_scope:
    cpu_verification: "PASS (Apple Silicon macOS arm64 + DGX Spark Linux aarch64)"
    live_gpu_training_or_serving: "NOT_RUN"
```

## 1. Pure Seeded `OM-2` Static Hazard Audit (`omega-inspector scan --strict`)

| Source File | Verdict | Exit Code | Functions | Max Regs | Hazards (`reg_over`, `nested_new`, `unbounded_while`, `call_cycles`, `zeon_retry_trap`) |
|---|---|---:|---:|---:|---|
| `src/omsci_mrmoe_collider.om` | `CLEAN` | `0` | `36` | `13` | `0 / 0 / 0 / 0 / 0` |
| `src/omsci_oz_mrmoe_publish.om` | `CLEAN` | `0` | `23` | `11` | `0 / 0 / 0 / 0 / 0` |
| `src/omsci_core.om` | `CLEAN` | `0` | `28` | `11` | `0 / 0 / 0 / 0 / 0` |

## 2. Cross-Platform `OM-2` Execution & Capsule Parity (`sh verify.sh`)

| Platform | Collider Digest | 672-Byte `OMSC01` Capsule SHA-256 | `omh08_x0` | `root_digest` | Wall Time | Throughput | Tamper Control (byte 192) |
|---|---|---|---|---|---:|---:|---|
| **MacBook Apple Silicon** (`Darwin arm64`, `target a64macos`) | `0xf77a6b7b8e8700b8` | `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` | `0x86d99b813870c40b` | `0x11029e67389855be` | `137,851 us` | `1,901 ksteps/s` | `publish rc=61` (`0` bytes), `inspector rc=61` |
| **DGX Spark Grace** (`Linux aarch64`) | `0xf77a6b7b8e8700b8` | `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` | `0x86d99b813870c40b` | `0x11029e67389855be` | `163,154 us` | `1,606 ksteps/s` | `publish rc=61` (`0` bytes), `inspector rc=61` |

### Verified Collider Gate Metrics (`5/5` Gates, `6/6` Negative Controls)
- `G1_bw_causal_lag`: `sync16_spike_B=9000000000`, `async_B=2039062500`, `stall_128_29=4.41x`, `jitter_B=0`, `acausal_refused=1`
- `G2_dyck4_varswap`: `steps=262144`, `om4_rotor_rg_ok=262144` (`100.00%`), `e1_frozen_ok=28897` (`11.02%`), `e3_rand_ok=162098` (`61.84%`), `e3_raw_spurious=32819`, `rg_fires=65465`
- `G3_prefix128_compact`: `toks=8192`, `trig=512`, `dense_tiles=4`, `occ_pct=100`, `ragged_occ_pct=6.25`, `causal_inv=1`, `noncausal_topk_leaked=1`
- `G4_om4_feistel_1024`: `seqs=4096`, `steps=1024`, `om4_zero_drift=4096`, `bf16_drifted=4096`, `bwd_flop_ratio=4/3`

## 3. Formal Lean 4 Kernel Audit (`proofs/MrMoeProofs.lean`)

Verified independently on both **MacBook Lean `4.32.2`** and **DGX Spark Lean `4.36.0`** (`rc=0`, `0` errors, `0` warnings, `0 sorry`, `0 native_decide`; exact breakdown: `8/14` axiom-free `[]`, `2/14` `[propext]`, `3/14` `[propext, Quot.sound]`, `1/14` `[propext, Classical.choice, Quot.sound]`):
- `8` axiom-free (`[]`): `om4_16b_total_bytes`, `sync16_stall_ratio_128_29`, `async16_zero_jitter`, `mrmoe_vs_dense27b_ratio`, `prefix_sum_128_tile_exact`, `neg_ctrl_noncausal_topk_peeks_future`, `neg_ctrl_bf16_feistel_absorbs_lsb`, `neg_ctrl_isoflop_underreport`
- `2` `[propext]`: `om4_rotor_and_hadamard4_orthogonal`, `causal_rg_prefix_invariant`
- `3` `[propext, Quot.sound]`: `causal_lag_dag_acyclic`, `frozen_vector_cannot_invert_parity`, `neg_ctrl_acausal_zero_lag_cycle`
- `1` `[propext, Classical.choice, Quot.sound]`: `om4_feistel_exact_inverse`

## 4. Companion Scope Clarification

- `receipts/wolfram_oz_mrmoe_checks.md` (pinned in `paper/oz_mrmoe_SHA256SUMS.txt`, left byte-untouched) records exact rational bandwidth & tile-occupancy identities only; see companion `receipts/wolfram_oz_mrmoe_checks.scope.md` (`gpu_verdict: NOT_RUN`).
