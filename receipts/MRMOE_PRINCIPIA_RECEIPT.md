# MR-MoE Principia Falsification Collider & `OMSC01` Publication Receipt (`oz_mrmoe`)

- **Live Zenodo DOI (HTTP 200 verified):** [`10.5281/zenodo.24665124`](https://zenodo.org/records/24665124) (alphaXiv pending web draft clear `01a22919-5059-7aa7-b37a-2fe0e00907d5`, then `sh publish_bundle.sh --alphaxiv-only oz_mrmoe MrMoeProofs.lean mr-moe-causal-lag-om4-rotors-exact-feistel`).
- **3-Node Bit-Exact `OMSC01` Capsule Parity (`paper/oz_mrmoe.omp`, 672 bytes):**
  - Apple Silicon MacBook (`a64macos`): `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` (`115.6 ms`, `2,267 ksteps/s`)
  - DGX Spark Cortex-X925 (`aarch64-linux`): `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` (`106.0 ms`, `2,473 ksteps/s`)
  - Raspberry Pi 5 `hub` (`aarch64-linux`): `e38d1e9e56efed99c083d02f5dd2a40981ac0a19a6efd01784efed3d67f5a301` (`215.3 ms`, `1,217 ksteps/s`)
- **Lean 4.36.0 (`proofs/MrMoeProofs.lean`):** `14/14` theorems PASS, `0 sorry`, `0 native_decide`, `[propext, Classical.choice, Quot.sound]`, `4/4` broken-model negative controls refuted.
- **262,144-Step Falsification Summary (`src/omsci_mrmoe_collider.om`, `digest=0xf77a6b7b8e8700b8`):**
  - **Pillar 1 (`G1_bw_causal_lag`):** Sync-16 spike `9.00 GB` (`32.97 ms`, `128/29 = 4.41x` stall) vs Async-16 causal-lag `2.0390625 GB/tok` (`7.47 ms`, `133.9 tok/s`, `0` B jitter, `7.45x` faster than `OM4 Dense 27B`, `13.24x` faster than `FP8 Dense 27B`).
  - **Pillar 2 (`G2_dyck4_varswap`):** `OM4 Rotor + Causal RG Gate` = **`262,144/262,144` (`100.00%`)** (`65,465` exact surprise fires) vs `E1 Frozen Vector` = **`28,897/262,144` (`11.02%`)** vs `E3 Random Firing` = **`162,098/262,144` (`61.84%`)** vs `E3 Raw Shift` = `32,819` spurious boilerplate false alarms.
  - **Pillar 3 (`G3_prefix128_compact`):** `512` triggers / `8,192` tokens compacted into `4` dense `128`-wide `OMMA.SF.SP.168128` tiles (`100%` occupancy vs `6.25%` ragged = `16x` fewer launches), causal prefix invariance verified (`noncausal_topk_leaked=1`).
  - **Pillar 4 (`G4_om4_feistel_1024`):** `4,096` sequences × `1,024` reversible Feistel steps: `OM4` exact integer = **`4,096/4,096` (`0 ULP` drift)** vs `BF16` = **`4,096/4,096` corrupted by LSB absorption**, exact `4/3` (`+33.33%`) backward recompute FLOP accounting.

```yaml
audit_metadata:
  lean_files_passed: 1
  lean_files_total: 1
  sorry_count: 0
  native_decide_count: 0
  axioms: [propext, Classical.choice, Quot.sound]
  negative_control: refuted (6 pure-OM-2 collider controls + 4 Lean 4 broken-model controls + publish rc=61/67)
  broken_model_controls:
    - { name: "neg_ctrl_acausal_zero_lag_cycle", refuted: true }
    - { name: "neg_ctrl_noncausal_topk_peeks_future", refuted: true }
    - { name: "neg_ctrl_bf16_feistel_absorbs_lsb", refuted: true }
    - { name: "neg_ctrl_isoflop_underreport", refuted: true }
```
