# Wolfram Symbolic & Numeric Verification Receipt — `oz_mrmoe` (MR-MoE Principia)

- **Tool:** `wolfram:WolframLanguageEvaluator` (2026-11-29)
- **Scope:** Exact rational and numeric verification of Pillars 1–4 of Multi-Rate Mixture-of-Experts (`MR-MoE`) with Async Causal-Lag Pipelining, `OM4` Orthogonal Rotors + Causal Renormalization (`RG`) Error Gating, Prefix-Sum `128`-Tile Compaction for Blackwell `OMMA.SF.SP.168128`, and `OM4` Exact Integer Feistel Reversibility.

## Exact Verified Identities

| Quantity | Exact Rational / Symbolic | Decimal | Status |
|---|---|---|---|
| `OM4` bytes/weight (`4`-bit + `1` `UE8M0` / `16`) | `9/16` | `0.5625` B/weight | VERIFIED |
| `16B` Fast-only step (`2B` weights) on `273 GB/s` GB10 | `9/8` GB / `273` GB/s | `4.120879 ms` (`4.12 ms`) | VERIFIED |
| `16B` Fast+Med step (`6B` weights) on `273 GB/s` GB10 | `27/8` GB / `273` GB/s | `12.362637 ms` (`12.36 ms`) | VERIFIED |
| `16B` Sync-16 aligned spike (`16B` weights) | `9` GB / `273` GB/s | `32.967033 ms` (`32.97 ms`) | VERIFIED |
| Async causal-lag steady stream (`2 + 4/4 + 10/16`) | `29/8 = 3.625` B weights (`2.0390625` GB) | `7.469093 ms` (`133.885 tok/s`, `0%` jitter) | VERIFIED |
| Sync-16 peak / mean latency stall ratio | `128/29` | `4.413793x` (`4.41x`) | VERIFIED |
| `OM4 Dense 27B` decode latency / throughput | `243/16` GB / `273` GB/s | `55.631868 ms` (`17.975 tok/s`) | VERIFIED |
| Async `MR-MoE 16B` speedup vs `OM4 Dense 27B` | `216/29` | `7.448276x` (`7.4x`) | VERIFIED |
| Async `MR-MoE 16B` speedup vs `FP8 Dense 27B` | `384/29` | `13.241379x` (`13.2x`) | VERIFIED |
| `OM4` Walsh-Hadamard $R_4 = H_4/2$ orthogonality & $\det$ | $R_4^T R_4 = I_4$, $\det(R_4) = 1$, $R_{\text{swap}} R_{\text{neg}} \ne R_{\text{neg}} R_{\text{swap}}$ | `True, 1, True` | VERIFIED |
| Prefix-sum `128`-tile compaction (`512` / `8,192` trig) | `64` ragged (`6.25%` occ) -> `4` dense (`100%` occ) | `16x` fewer `OMMA.SF.SP.168128` tiles | VERIFIED |
| `BF16` Feistel absorption `BF16(BF16(256+1)-256)` | `0 != 1` (LSB destroyed) | `0.0` (exact drift witness) | VERIFIED |
| Reversible Feistel training FLOP overhead | `4/3` (full), `5/4` (shared proj) | `+33.33%`, `+25.00%` | VERIFIED |
