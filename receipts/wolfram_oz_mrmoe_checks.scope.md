# Companion Hardware Scope Note for `receipts/wolfram_oz_mrmoe_checks.md`

```yaml
audit_metadata:
  companion_for: "receipts/wolfram_oz_mrmoe_checks.md"
  upstream_pinned_sha256: "bc1bdc72ad6816db0dfe9ff89727292c0eece0667f5117757ed0e5598f04823d"
  gpu_silicon:
    verdict: "NOT_RUN"
    scope: "analytical_bandwidth_and_rational_identities_only"
  lean4:
    file: "proofs/MrMoeProofs.lean"
    sorry_count: 0
    native_decide_count: 0
    axioms: [propext, Classical.choice, Quot.sound]
    negative_control: "refuted (4/4 broken-model controls)"
    broken_model_controls: [neg_ctrl_acausal_zero_lag_cycle, neg_ctrl_noncausal_topk_peeks_future, neg_ctrl_bf16_feistel_absorbs_lsb, neg_ctrl_isoflop_underreport]
```

## Scope Clarification

`receipts/wolfram_oz_mrmoe_checks.md` is pinned verbatim by `paper/oz_mrmoe_SHA256SUMS.txt` (`bc1bdc72ad6816db0dfe9ff89727292c0eece0667f5117757ed0e5598f04823d`) and is therefore kept byte-untouched.

All `273 GB/s` LPDDR5x latency ratios (`4.12 ms`, `12.36 ms`, `32.97 ms`, `7.47 ms`, `128/29 = 4.41x`, `216/29 = 7.45x`, `384/29 = 13.24x`) and `128`-wide `OMMA.SF.SP.168128` tile-compaction counts reported in `receipts/wolfram_oz_mrmoe_checks.md` are **exact rational analytical identities** corroborated by the 262,144-step pure-`OM-2` CPU collider (`src/omsci_mrmoe_collider.om`) and Lean 4 proofs (`proofs/MrMoeProofs.lean`).

- **Live Blackwell GB10 GPU kernel / training / serving execution:** **`NOT_RUN`** (zero live GPU silicon pass is claimed).
