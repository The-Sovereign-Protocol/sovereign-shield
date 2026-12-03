# Sparse Index-Keyed ASP Bitfield Specification

Adapted from [`ameensol/privacy-pools`](https://github.com/ameensol/privacy-pools/blob/main/zkREADME.md) for fast client-side browser WASM proving on Solana.

---

## 1. Leaf Sentinel Encoding

Both `R_state` and `R_asp` are depth-`20` Poseidon Merkle trees (`2^20 = 1,048,576` capacity).
Rather than duplicating 32-byte commitments in `R_asp`, `R_asp` is indexed by the exact same `leafIndex` as `R_state`, and each leaf takes one of two constant field elements:

```text
ALLOWED = trunc248(Keccak256("SOVEREIGN_SHIELD_ALLOWED"))
BLOCKED = trunc248(Keccak256("SOVEREIGN_SHIELD_BLOCKED"))
EMPTY   = trunc248(Keccak256("SOVEREIGN_SHIELD_EMPTY"))   // default zero leaf
```

## 2. Bitfield Serialization (`1 bit / deposit`)

- Off-chain IPFS / CDN snapshots store a compact bitset `bits[0 .. ceil(leafCount / 8) - 1]`:
  - Bit `1` at position `i` => leaf `i` in `R_asp` is `ALLOWED`.
  - Bit `0` at position `i` => leaf `i` in `R_asp` is `BLOCKED` (or `EMPTY` for `i >= leafCount`).
- At `1,000,000` deposits, the entire ASP set downloads as **~125 KB** (vs. `32 MB` for raw 32-byte leaves).
- **Set Intersection:** Computing the intersection of two ASPs (`ASP_A ∩ ASP_B`) is a local bitwise `AND` over the two downloaded bitfields before building `π_asp`.

## 3. On-Chain Root Registry & Slashing Rules

- Any bonded ASP can publish `(asp_id, root, leaf_count, ipfs_cid, published_slot)`.
- **Inclusion Delay:** Policies specify `min_maturity_slots` (e.g. `~216,000` slots / ~24h–72h) before a newly deposited `C_0` can be flagged `ALLOWED` for shielded CPI betting.
- **Equivocation Slashing:** Signing two different `(root, ipfs_cid)` tuples for the same `(asp_id, leaf_count)` is deterministically provable on-chain and slashes the ASP's bond.
- **Ragequit Guarantee:** Regardless of ASP liveness or blocking, any original `depositor` can exit via `ragequit` directly to their own deposit address without an `R_asp` proof.
